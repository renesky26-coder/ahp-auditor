"""AHP Auditor · conferência independente em Python (NumPy, SciPy, SALib, statsmodels).

Mesma lógica do script em R exportado pelo app: lê o JSON de auditoria e os CSVs e
recalcula pesos, consistência, classes, Spearman, VIF, seleção de variáveis e Sobol.

Uso:  python conferencia.py auditoria_ahp.json [pontos_amostrados.csv] [pontos_fuzzy.csv]
Requer: pip install numpy scipy pandas SALib statsmodels
"""
import json
import sys

import numpy as np
import pandas as pd
from scipy import stats

RESULTS = []


def conf(item, app, r, tol=1e-6):
    a = np.atleast_1d(np.array(app, dtype=float)).ravel()
    b = np.atleast_1d(np.array(r, dtype=float)).ravel()
    tol = np.atleast_1d(np.array(tol, dtype=float))
    if a.shape != b.shape or np.isnan(a).any() or np.isnan(b).any():
        RESULTS.append((item, None, float(tol.max()), None))
    else:
        d = np.abs(a - b)
        RESULTS.append((item, float(d.max()), float(tol.max()), bool(np.all(d <= tol))))
    ok = RESULTS[-1][3]
    print(f"  {item:<58} {'não comparável' if ok is None else 'aprovado' if ok else 'FALHOU'}")


def num1(s):
    s = str(s)
    if "/" in s:
        p, q = s.split("/")
        return float(p) / float(q)
    return float(s)


def matriz(m):
    return np.array([[num1(v) for v in row] for row in m], dtype=float)


def nullsafe(x):
    return np.array([np.nan if v is None else v for v in x], dtype=float)


def w_ev(A):
    vals, vecs = np.linalg.eig(A)
    w = np.abs(np.real(vecs[:, np.argmax(np.real(vals))]))
    return w / w.sum()


def w_geo(A):
    g = np.exp(np.log(A).mean(axis=1))
    return g / g.sum()


def w_ari(A):
    return (A / A.sum(axis=0)).mean(axis=1)


PESOS = {"ev": w_ev, "geo": w_geo, "ari": w_ari}
RI = {"saaty": [0, 0, .58, .90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49, 1.51, 1.48, 1.56, 1.57, 1.59],
      "al": [0, 0, .5245, .8815, 1.1086, 1.2479, 1.3417, 1.4056, 1.4499, 1.4854, 1.5141, 1.5365, 1.5551, 1.5713, 1.5838]}


def lam_max(A, w):
    return float(np.mean((A @ w) / w))


def cr_of(A, w, ri):
    n = len(A)
    return ((lam_max(A, w) - n) / (n - 1)) / ri[n - 1] if n >= 3 else np.nan


def gci(A):
    w, n, s = w_geo(A), len(A), 0.0
    for i in range(n - 1):
        for j in range(i + 1, n):
            s += np.log(A[i, j] * w[j] / w[i]) ** 2
    return 2 * s / ((n - 1) * (n - 2))


def vif(X):
    return np.diag(np.linalg.inv(np.corrcoef(X, rowvar=False)))


def selecao(X, names, rho, th_rho, th_vif, manter):
    keep, bloq = list(range(len(names))), set()
    while True:
        best = None
        for x in range(len(keep)):
            for y in range(x + 1, len(keep)):
                a, b = keep[x], keep[y]
                r = abs(rho[a, b])
                if r > th_rho and (a, b) not in bloq and (best is None or r > best[2]):
                    best = (a, b, r)
        if best is None:
            break
        a, b, _ = best
        if names[a] in manter and names[b] in manter:
            bloq.add((a, b))
            continue
        v = dict(zip(keep, vif(X[:, keep])))
        if names[a] in manter:
            sai = b
        elif names[b] in manter:
            sai = a
        elif abs(v[a] - v[b]) > 1e-9:
            sai = a if v[a] > v[b] else b
        else:
            ma = np.mean([abs(rho[a, j]) for j in keep if j != a])
            mb = np.mean([abs(rho[b, j]) for j in keep if j != b])
            sai = a if ma > mb + 1e-12 else b
        keep.remove(sai)
    while len(keep) > 1:
        v = dict(zip(keep, vif(X[:, keep])))
        if max(v.values()) <= th_vif:
            break
        cand = {i: x for i, x in v.items() if names[i] not in manter and x > th_vif}
        if not cand:
            break
        keep.remove(max(cand, key=cand.get))
    return [names[i] for i in keep]


def sobol_salib(ev, k, N, seed):
    """Mesmo desenho A, B, A_B^(i) do app, analisado pelo SALib (Saltelli 2010 / Jansen 1999)."""
    from SALib.analyze import sobol
    rng = np.random.default_rng(seed)
    A, B = rng.random((N, k)), rng.random((N, k))
    rows = []
    for j in range(N):
        rows.append(A[j])
        for i in range(k):
            ab = A[j].copy()
            ab[i] = B[j, i]
            rows.append(ab)
        rows.append(B[j])
    Y = ev(np.array(rows))                      # (N*(k+2)) x q
    prob = {"num_vars": k, "names": [f"x{i}" for i in range(k)], "bounds": [[0, 1]] * k}
    num1 = np.zeros(k); numT = np.zeros(k); V = 0.0
    for o in range(Y.shape[1]):                 # índices por saída, agregados pela variância
        y = Y[:, o]
        blk = y.reshape(N, k + 2)
        v = np.var(np.r_[blk[:, 0], blk[:, -1]])
        if v <= 0:
            continue
        r = sobol.analyze(prob, y, calc_second_order=False, print_to_console=False, conf_level=0.95, num_resamples=2)
        num1 += r["S1"] * v; numT += r["ST"] * v; V += v
    return num1 / V, numT / V


SC = np.array([1/9, 1/8, 1/7, 1/6, 1/5, 1/4, 1/3, 1/2, 1, 2, 3, 4, 5, 6, 7, 8, 9]); LS = np.log(SC)


def pos_of(v):
    l = np.log(v)
    if l <= LS[0]:
        return 0.0
    if l >= LS[16]:
        return 16.0
    t = int(np.max(np.where(LS <= l)[0]))
    return t + (l - LS[t]) / (LS[t + 1] - LS[t])


def val_at(p):
    p = min(16.0, max(0.0, p)); t = min(15, int(np.floor(p))); fr = p - t
    return float(np.exp(LS[t] + fr * (LS[t + 1] - LS[t])))


def main():
    J = json.load(open(sys.argv[1], encoding="utf-8"))
    arq_pontos = sys.argv[2] if len(sys.argv) > 2 else None
    arq_fuzzy = sys.argv[3] if len(sys.argv) > 3 else None
    print("Conferência do AHP Auditor", J["meta"]["versao"], "· projeto:", J["meta"]["projeto"])
    metodo, ri = J["meta"]["metodo"], RI[J["meta"]["tabela_RI"]]
    Ms = [matriz(m["matriz"]) for m in J["matrices"]]
    lam = np.array([m["peso_normalizado"] for m in J["matrices"]])
    agg = J["results"]["agregacao"]

    def modelo(Ms):
        if len(Ms) == 1:
            return PESOS[metodo](Ms[0]), Ms[0]
        if agg == "AIJ":
            G = np.exp(sum(l * np.log(M) for M, l in zip(Ms, lam)))
            return PESOS[metodo](G), G
        W = np.column_stack([PESOS[metodo](M) for M in Ms])
        g = np.exp(np.log(W) @ lam)
        return g / g.sum(), None

    print("1. Pesos e consistência")
    w, G = modelo(Ms); n = len(w); res = J["results"]
    if agg == "AIP":
        conf("Pesos do grupo (AIP)", res["pesos"], w)
    else:
        lm = lam_max(G, w)
        conf("Pesos usados no modelo", res["pesos_usados"], w)
        conf("Pesos pelo autovetor principal", res["pesos_EV"], w_ev(G))
        conf("Pesos pela média geométrica (RGMM)", res["pesos_RGMM"], w_geo(G))
        conf("Pesos pela média aritmética", res["pesos_aritmetica"], w_ari(G))
        conf("Lambda max", res["lambda_max"], lm)
        conf("Índice de consistência (CI)", res["CI"], (lm - n) / (n - 1))
        if res.get("CR") is not None:
            conf("Razão de consistência (CR)", res["CR"], cr_of(G, w, ri))
        if n > 2:
            conf("Índice de consistência geométrico (GCI)", res["GCI"], gci(G))
    for c in J["criteria"]:
        if c.get("classes"):
            conf(f"Pesos locais das classes de {c['nome']}", c["classes"]["resultado"]["pesos_locais"], PESOS[metodo](matriz(c["classes"]["matriz"])))

    S = J.get("selecao_variaveis")
    if S and arq_pontos:
        print("2. Seleção de variáveis")
        df = pd.read_csv(arq_pontos, sep=";", decimal=",")
        names = S["labels"]
        X = df[names].dropna().to_numpy(float)
        conf("Número de pontos completos", S["n"], len(X), 0)
        rho, p = stats.spearmanr(X)
        np.fill_diagonal(p, 0)
        conf("Matriz de correlação de Spearman", S["rho"], rho, 1e-9)
        conf("Valores-p de Spearman (aproximação t)", S["p"], p, 1e-6)
        try:
            from statsmodels.stats.outliers_influence import variance_inflation_factor as vif_sm
            import statsmodels.api as sm
            Xc = sm.add_constant(X)
            vs = np.array([vif_sm(Xc, i + 1) for i in range(len(names))])
            conf("VIF inicial (statsmodels, OLS; tolerância relativa)", nullsafe(S["vif0"]), vs, 1e-6 * np.maximum(1, np.abs(vs)))
        except ImportError:
            conf("VIF inicial (tolerância relativa)", nullsafe(S["vif0"]), vif(X), 1e-6 * np.maximum(1, np.abs(vif(X))))
        manter = [nm for nm, fz in zip(names, S["forced"]) if fz]
        keep_app = [names[i] for i in S["keep"]]
        keep_py = selecao(X, names, rho, S["thrR"], S["thrV"], manter)
        print("  aceitas pelo app:", ", ".join(keep_app), "\n  aceitas aqui:    ", ", ".join(keep_py))
        conf("Mesmo conjunto de variáveis aceitas", 0, 0 if set(keep_py) == set(keep_app) else 1, 0)

    SA = (J.get("sobol") or {}).get("A")
    if SA:
        print("3. Sobol: julgamentos → pesos (SALib)")
        pares = [tuple(p) for p in SA["pares"]]
        pos = [[pos_of(M[i, j]) for i, j in pares] for M in Ms]

        def evA(U):
            out = []
            for u in U:
                Mp = []
                for e, M in enumerate(Ms):
                    M = M.copy()
                    for f, (i, j) in enumerate(pares):
                        v = val_at(pos[e][f] + (2 * u[f] - 1) * SA["steps"])
                        M[i, j], M[j, i] = v, 1 / v
                    Mp.append(M)
                out.append(modelo(Mp)[0])
            return np.array(out)
        s1, st = sobol_salib(evA, len(pares), 1024, 7)
        conf("Sobol (julgamentos): índices totais S_T", SA["STagg"], st, np.maximum(.03, 2 * np.array(SA["STaggCI"])))
        conf("Sobol (julgamentos): primeira ordem S", SA["Sagg"], s1, np.maximum(.03, 2 * np.array(SA["SaggCI"])))

    SB = (J.get("sobol") or {}).get("B")
    if SB and arq_fuzzy:
        print("4. Sobol espacial: pesos → índice nos pontos (SALib)")
        fz = pd.read_csv(arq_fuzzy, sep=";", decimal=",")
        Z = fz.iloc[np.array(SB["linhas"]) - 1][SB["colunas"]].to_numpy(float)
        conf("Número de pontos usados", SB["nPontos"], len(Z), 0)
        lo, hi = np.array(SB["lo"]), np.array(SB["hi"])

        def evB(U):
            W = lo + U * (hi - lo)
            W = W / W.sum(axis=1, keepdims=True)
            return W @ Z.T
        s1, st = sobol_salib(evB, Z.shape[1], 1024, 8)
        conf("Sobol (pesos): índices totais S_T", SB["STagg"], st, np.maximum(.03, 2 * np.array(SB["STaggCI"])))
        conf("Sobol (pesos): primeira ordem S", SB["Sagg"], s1, np.maximum(.03, 2 * np.array(SB["SaggCI"])))

    ok = [r for r in RESULTS if r[3] is not None]
    print(f"\n{sum(r[3] for r in ok)} de {len(RESULTS)} itens aprovados.")
    sys.exit(0 if all(r[3] for r in ok) else 1)


if __name__ == "__main__":
    main()
