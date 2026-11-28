# =============================================================================
# Teste de conferência do AHP Auditor 2.2.0 no R
# Os dados de teste são gerados por fórmulas determinísticas, idênticas às usadas
# no app. Os valores em "app" foram calculados pelo AHP Auditor com esses dados.
# O R recalcula tudo de forma independente e compara item por item.
# Tudo roda dentro de local(): nenhum objeto do seu ambiente é criado ou alterado.
# =============================================================================
local({
t0 <- Sys.time()
# ---- 1. Dados de teste (mesmas fórmulas no app) ----
i <- 1:250
a <- sin(0.37 * i); b <- cos(0.23 * i); cc <- sin(0.71 * i + 1)
dd <- cos(1.13 * i); e <- sin(1.57 * i + 2); g <- cos(2.03 * i)
HAND <- 8 + 6 * a + 0.8 * dd
Altitude <- 40 + 9 * HAND + 12 * b
Declividade <- 9 + 5 * cc + 1.5 * a
TWI <- 11 - 0.45 * Declividade - 0.12 * HAND + 0.6 * e
Dist_drenagem <- 180 + 22 * HAND + 60 * cos(0.53 * i)
Precipitacao <- 1450 + 100 * g + 20 * a
NDVI <- 0.55 + 0.12 * sin(0.83 * i + 0.5) - 0.03 * cc
x <- data.frame(HAND, Altitude, Declividade, TWI, Dist_drenagem, Precipitacao, NDVI)
j <- 1:200
Z <- sapply(0:4, function(k) (1 + sin((k + 1) * 0.29 * j + k)) / 2)  # 5 critérios fuzzificados (0-1) em 200 pontos

# Matriz pareada dos critérios (HAND, Declividade, Distância à drenagem, Uso da Terra, Precipitação)
matriz <- function(sup) { M <- diag(5); for (r in seq_len(nrow(sup))) { M[sup[r, 1], sup[r, 2]] <- sup[r, 3]; M[sup[r, 2], sup[r, 1]] <- 1 / sup[r, 3] }; M }
M  <- matriz(rbind(c(1,2,2), c(1,3,3), c(1,4,4), c(1,5,5), c(2,3,2), c(2,4,3), c(2,5,3), c(3,4,2), c(3,5,2), c(4,5,1/2)))
Mc <- matriz(rbind(c(1,2,2), c(1,3,4), c(1,4,6), c(1,5,8), c(2,3,2), c(2,4,4), c(2,5,6), c(3,4,2), c(3,5,4), c(4,5,2)))  # classes de declividade

# ---- 2. Resultados calculados pelo AHP Auditor 2.2.0 ----
app <- list(
  w_ev = c(0.425153016838, 0.251754888063, 0.149815251022, 0.0764783571292, 0.0967984869479),
  w_geo = c(0.425543228422, 0.253487143096, 0.150622268115, 0.0753111340576, 0.0950362263095),
  w_ari = c(0.422928714996, 0.251112390624, 0.149884450892, 0.0775458433453, 0.0985286001421),
  lam = 5.09937439798, CI = 0.0248435994954, CR = 0.0221817852638, GCI = 0.0814687955172,
  w_classes = c(0.47099142239, 0.267695891163, 0.142502405672, 0.07514039773, 0.0436698830453),
  rho = c(0.972400710411, 0.269965151442, 0.263326453223, -0.470159842557, -0.459757884126, -0.944717707483, 0.908222531561, 0.887209715355, 0.258187683003, -0.442748715979, 0.213867997888, 0.206660970576, 0.0522382758124, -0.0960049920799, 0.197804252868, 0.00627811644986, 0.00611068977104, -0.250934574953, 0.215799548793, 0.0024042624682, 0.00310622569961),
  p = c(9.26978920041e-159, 1.50635586483e-05, 2.47178144569e-05, 3.74350658427e-15, 1.76717250961e-14, 4.24276918672e-122, 8.37505571162e-96, 2.74898140077e-85, 3.59429167895e-05, 2.00098147617e-13, 0.000663887637822, 0.00101342119734, 0.410859520718, 0.130060406228, 0.00167226736914, 0.921321495468, 0.923413212414, 6.01755296302e-05, 0.000591331540789, 0.969827793936, 0.961024711632),
  vif0 = c(28.2208595776, 22.0547517272, 16.3964026542, 20.1620476524, 5.74366135944, 1.03966366317, 1.06956903467),
  aceitas = c("Declividade", "Dist_drenagem", "Precipitacao", "NDVI"),
  vifF = c(1.13856882729, 1.10237073766, 1.03149242917, 1.06818192796),
  sobolA_S = c(0.401115192441, 0.0979041792598, 0.026422649917, 0.0356246742045, 0.161507346295, 0.0347096156913, 0.0554394794406, 0.0510313710717, 0.0655369445566, 0.0399373594997), sobolA_ST = c(0.388915595944, 0.106232914068, 0.0318174259583, 0.0330177297025, 0.164539194101, 0.0364950803991, 0.0564076240411, 0.0520135900424, 0.071775905539, 0.0424736242603),
  sobolA_ICS = c(0.0398470223054, 0.01792523608, 0.00732884445211, 0.00860277953271, 0.0144276363166, 0.00973959587482, 0.0104241925005, 0.00889599135982, 0.00672703647913, 0.00549851155073), sobolA_ICST = c(0.0303367878543, 0.00500316671778, 0.00181463865038, 0.00229833429016, 0.00955303069565, 0.00269355458891, 0.00416303369037, 0.00499971737869, 0.00520838063948, 0.00320070166611),
  sobolB_S = c(0.460910221241, 0.292021152069, 0.140226827096, 0.037476330458, 0.0612857218701), sobolB_ST = c(0.468322698947, 0.292721297615, 0.138678567425, 0.0395192355032, 0.0618143064569),
  sobolB_ICS = c(0.033870864266, 0.0277426480066, 0.00864182604412, 0.00301249315733, 0.00708112230145), sobolB_ICST = c(0.0240878736389, 0.0121566892047, 0.00738384431413, 0.00196078646507, 0.00445793720856)
)

# ---- 3. Recalculo independente no R ----
res <- data.frame(item = character(), max_diferenca = numeric(), tolerancia = numeric(), resultado = character())
conf <- function(item, app_v, r_v, tol = 1e-6) {
  d <- max(abs(as.numeric(app_v) - as.numeric(r_v))); ok <- all(abs(as.numeric(app_v) - as.numeric(r_v)) <= tol)
  res[nrow(res) + 1, ] <<- list(item, signif(d, 3), signif(max(tol), 3), if (ok) "aprovado" else "FALHOU")
  cat(sprintf("  %-55s %s\n", item, if (ok) "aprovado" else "FALHOU"))
}
w_ev  <- function(A) { ev <- eigen(A); k <- which.max(Re(ev$values)); w <- abs(Re(ev$vectors[, k])); w / sum(w) }
w_geo <- function(A) { gm <- exp(rowMeans(log(A))); gm / sum(gm) }
w_ari <- function(A) rowMeans(sweep(A, 2, colSums(A), "/"))
lam_max <- function(A, w) mean(as.vector(A %*% w) / w)
RI <- c(0, 0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49, 1.51, 1.48, 1.56, 1.57, 1.59)
gci <- function(A) { w <- w_geo(A); n <- nrow(A); s <- 0; for (p in 1:(n - 1)) for (q in (p + 1):n) s <- s + log(A[p, q] * w[q] / w[p])^2; 2 * s / ((n - 1) * (n - 2)) }

cat("\n1. AHP: pesos e consistência\n")
w <- w_ev(M); n <- 5; lm <- lam_max(M, w)
conf("Pesos pelo autovetor principal", app$w_ev, w)
conf("Pesos pela média geométrica (RGMM)", app$w_geo, w_geo(M))
conf("Pesos pela média aritmética", app$w_ari, w_ari(M))
conf("Lambda max", app$lam, lm)
conf("Índice de consistência (CI)", app$CI, (lm - n) / (n - 1))
conf("Razão de consistência (CR)", app$CR, ((lm - n) / (n - 1)) / RI[n])
conf("Índice de consistência geométrico (GCI)", app$GCI, gci(M))
conf("Pesos locais das classes de declividade", app$w_classes, w_ev(Mc))

cat("\n2. Seleção de variáveis\n")
rho <- cor(x, method = "spearman")
conf("Correlação de Spearman (21 pares)", app$rho, rho[upper.tri(rho)], 1e-9)
pv <- matrix(0, 7, 7)
for (p in 1:7) for (q in 1:7) if (p != q) pv[p, q] <- suppressWarnings(cor.test(x[[p]], x[[q]], method = "spearman", exact = FALSE)$p.value)
conf("Valores-p de Spearman", app$p, pv[upper.tri(pv)], 1e-9)
vif <- function(d) diag(solve(cor(d)))
v0 <- vif(x)
conf("VIF inicial (tolerância relativa)", app$vif0, v0, 1e-6 * pmax(1, abs(v0)))
selecao <- function(x, rho, th_rho, th_vif) {
  keep <- colnames(x)
  repeat {
    r <- abs(rho[keep, keep]); r[lower.tri(r, diag = TRUE)] <- 0
    if (max(r) <= th_rho) break
    ij <- which(r == max(r), arr.ind = TRUE)[1, ]; a1 <- rownames(r)[ij[1]]; b1 <- colnames(r)[ij[2]]
    v <- vif(x[, keep])
    sai <- if (abs(v[a1] - v[b1]) > 1e-9) { if (v[a1] > v[b1]) a1 else b1 } else {
      if (mean(abs(rho[a1, setdiff(keep, a1)])) > mean(abs(rho[b1, setdiff(keep, b1)])) + 1e-12) a1 else b1 }
    cat(sprintf("    removida %s (|rho| = %.3f com %s)\n", sai, max(r), setdiff(c(a1, b1), sai)))
    keep <- setdiff(keep, sai)
  }
  repeat {
    if (length(keep) < 2) break
    v <- vif(x[, keep]); if (max(v) <= th_vif) break
    sai <- names(which.max(v)); cat(sprintf("    removida %s (VIF = %.2f)\n", sai, max(v))); keep <- setdiff(keep, sai)
  }
  keep
}
aceitas <- selecao(x, rho, 0.7, 5)
cat("    aceitas no app:", paste(app$aceitas, collapse = ", "), "\n    aceitas no R:  ", paste(aceitas, collapse = ", "), "\n")
conf("Mesmas variáveis aceitas", 0, as.numeric(!setequal(aceitas, app$aceitas)), 0)
vf <- vif(x[, app$aceitas])
conf("VIF final das aceitas", app$vifF, vf, 1e-6 * pmax(1, abs(vf)))
if (requireNamespace("usdm", quietly = TRUE)) {
  u <- tryCatch({ v1 <- usdm::vifcor(x, th = 0.7, method = "spearman"); rest <- setdiff(names(x), v1@excluded)
                  setdiff(rest, usdm::vifstep(x[, rest], th = 5)@excluded) }, error = function(err) NULL)
  if (!is.null(u)) { cat("    aceitas no usdm:", paste(u, collapse = ", "), "\n"); conf("Mesmas variáveis do pacote usdm", 0, as.numeric(!setequal(u, app$aceitas)), 0) }
}

cat("\n3. Sobol (amostras do R, independentes das do app; pode levar alguns segundos)\n")
sobol_R <- function(ev, k, N, seed) {
  set.seed(seed); A <- matrix(runif(N * k), N, k); B <- matrix(runif(N * k), N, k)
  fA <- ev(A); fB <- ev(B); ABi <- function(m) { AB <- A; AB[, m] <- B[, m]; ev(AB) }
  sAB <- 0; for (m in seq_len(k)) sAB <- sAB + colSums(ABi(m))
  c0 <- (colSums(fA) + colSums(fB) + sAB) / (N * (k + 2))
  mu <- (colSums(fA) + colSums(fB)) / (2 * N); V <- (colSums(fA^2) + colSums(fB^2)) / (2 * N) - mu^2
  S1 <- ST <- numeric(k)
  for (m in seq_len(k)) { dlt <- ABi(m) - fA; S1[m] <- sum(colMeans(sweep(fB, 2, c0) * dlt)); ST[m] <- sum(colMeans(dlt^2)) / 2 }
  list(S = S1 / sum(V), ST = ST / sum(V))
}
LS <- log(c(1/9, 1/8, 1/7, 1/6, 1/5, 1/4, 1/3, 1/2, 1, 2:9))
pos_of <- function(v) { l <- log(v); if (l <= LS[1]) return(0); if (l >= LS[17]) return(16); t <- max(which(LS <= l)); (t - 1) + (l - LS[t]) / (LS[t + 1] - LS[t]) }
val_at <- function(p) { p <- min(16, max(0, p)); t <- min(15, floor(p)); fr <- p - t; exp(LS[t + 1] + fr * (LS[t + 2] - LS[t + 1])) }
pares <- t(combn(5, 2)); pos <- apply(pares, 1, function(ij) pos_of(M[ij[1], ij[2]]))
fA_mod <- function(u) { Mp <- M; for (f in seq_len(nrow(pares))) { v <- val_at(pos[f] + (2 * u[f] - 1)); Mp[pares[f, 1], pares[f, 2]] <- v; Mp[pares[f, 2], pares[f, 1]] <- 1 / v }; w_ev(Mp) }
rA <- sobol_R(function(U) t(apply(U, 1, fA_mod)), 10, 2048, 1)
conf("Sobol julgamentos -> pesos: índices totais", app$sobolA_ST, rA$ST, pmax(0.03, 2 * app$sobolA_ICST))
conf("Sobol julgamentos -> pesos: primeira ordem", app$sobolA_S, rA$S, pmax(0.03, 2 * app$sobolA_ICS))
lo <- w * 0.8; hi <- w * 1.2
evB <- function(U) { W <- sweep(sweep(U, 2, hi - lo, "*"), 2, lo, "+"); W <- W / rowSums(W); W %*% t(Z) }
rB <- sobol_R(evB, 5, 2048, 2)
conf("Sobol pesos -> índice nos pontos: índices totais", app$sobolB_ST, rB$ST, pmax(0.03, 2 * app$sobolB_ICST))
conf("Sobol pesos -> índice nos pontos: primeira ordem", app$sobolB_S, rB$S, pmax(0.03, 2 * app$sobolB_ICS))

cat("\n==================== RESUMO ====================\n")
print(res, row.names = FALSE, right = FALSE)
cat(sprintf("\n%d de %d itens aprovados (%s, %.1f s)\n", sum(res$resultado == "aprovado"), nrow(res), R.version.string, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
})
