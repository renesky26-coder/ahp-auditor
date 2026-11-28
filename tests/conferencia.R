# =============================================================================
# AHP Auditor 2.2.0 · conferência independente em R
# Projeto: (qualquer projeto) · script gerado em 2026-11-27 (modelo genérico; o app gera uma cópia com os dados do seu projeto)
#
# Recalcula, sem usar o app, tudo o que está no JSON de auditoria e compara:
# pesos (autovetor, média geométrica e aritmética), lambda max, CI, CR, GCI,
# pesos das classes, Spearman, valores-p, VIF, seleção de variáveis e os índices
# de Sobol (com amostras do próprio R, independentes das do app).
#
# Requer: install.packages("jsonlite")      Opcional: install.packages("usdm")
# Uso: coloque os arquivos na mesma pasta, ajuste os nomes abaixo e rode tudo.
# A saída completa fica também em "conferencia_R.txt" (anexe ao apêndice).
# =============================================================================

arq_json   <- "auditoria_ahp.json"     # aba "JSON de auditoria" do app
arq_pontos <- "pontos_amostrados.csv"  # CSV usado na seleção de variáveis (ou NA)
arq_fuzzy  <- "pontos_fuzzy.csv"       # CSV usado no Sobol espacial (ou NA)
sep_csv <- ";"; dec_csv <- ","         # use sep_csv <- "," e dec_csv <- "." para CSV em formato inglês
N_sobol <- 1024                        # amostras-base do Sobol no R

library(jsonlite)
sink("conferencia_R.txt", split = TRUE)
J <- fromJSON(arq_json, simplifyVector = FALSE)
cat("Conferência do AHP Auditor", J$meta$versao, "· projeto:", J$meta$projeto, "\n")
cat("R", R.version$major, ".", R.version$minor, " · ", format(Sys.time()), "\n\n", sep = "")

# ---------------------------------------------------------------- utilidades
vec <- function(x) as.numeric(unlist(x))
vecn <- function(x) vapply(x, function(v) if (is.null(v)) NA_real_ else as.numeric(v), 0)  # mantém posições de valores nulos
num1 <- function(s) {
  s <- as.character(s)
  if (grepl("/", s, fixed = TRUE)) { p <- as.numeric(strsplit(s, "/", fixed = TRUE)[[1]]); p[1] / p[2] } else as.numeric(s)
}
matriz <- function(m) {
  n <- length(m); M <- matrix(0, n, n)
  for (i in seq_len(n)) for (j in seq_len(n)) M[i, j] <- num1(m[[i]][[j]])
  M
}
mat <- function(x) do.call(rbind, lapply(x, function(r) vapply(r, function(v) if (is.null(v)) NA_real_ else as.numeric(v), 0)))

itens <- character(); difs <- numeric(); tols <- numeric(); oks <- logical()
conf <- function(item, app, r, tol = 1e-6) {
  a <- as.numeric(unlist(app)); b <- as.numeric(unlist(r)); d <- NA; ok <- NA
  if (length(a) == length(b) && length(a) > 0 && !anyNA(a) && !anyNA(b)) {
    d <- max(abs(a - b)); ok <- all(abs(a - b) <= tol)
  }
  itens <<- c(itens, item); difs <<- c(difs, d); tols <<- c(tols, max(tol)); oks <<- c(oks, ok)
  cat(sprintf("  %-58s %s\n", item, if (is.na(ok)) "não comparável" else if (ok) "aprovado" else "FALHOU"))
}

# ---------------------------------------------------------------- AHP
w_ev  <- function(A) { e <- eigen(A); k <- which.max(Re(e$values)); w <- abs(Re(e$vectors[, k])); w / sum(w) }
w_geo <- function(A) { g <- exp(rowMeans(log(A))); g / sum(g) }
w_ari <- function(A) rowMeans(sweep(A, 2, colSums(A), "/"))
pesos <- function(A, m) switch(m, ev = w_ev(A), geo = w_geo(A), ari = w_ari(A))
lam_max <- function(A, w) mean(as.vector(A %*% w) / w)
RI <- list(saaty = c(0, 0, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49, 1.51, 1.48, 1.56, 1.57, 1.59),
           al    = c(0, 0, 0.5245, 0.8815, 1.1086, 1.2479, 1.3417, 1.4056, 1.4499, 1.4854, 1.5141, 1.5365, 1.5551, 1.5713, 1.5838))
cr_of <- function(A, w, ri) { n <- nrow(A); if (n < 3) return(NA); ((lam_max(A, w) - n) / (n - 1)) / ri[n] }
gci <- function(A) {
  w <- w_geo(A); n <- nrow(A); s <- 0
  for (i in 1:(n - 1)) for (j in (i + 1):n) s <- s + log(A[i, j] * w[j] / w[i])^2
  2 * s / ((n - 1) * (n - 2))
}

metodo <- J$meta$metodo; ri <- RI[[J$meta$tabela_RI]]
Ms  <- lapply(J$matrices, function(m) matriz(m$matriz))
lam <- vapply(J$matrices, function(m) as.numeric(m$peso_normalizado), 0)
agg <- J$results$agregacao
modelo <- function(Ms) {
  if (length(Ms) == 1) return(list(w = pesos(Ms[[1]], metodo), G = Ms[[1]]))
  if (agg == "AIJ") {
    G <- exp(Reduce(function(a, b) a + b, Map(function(M, l) l * log(M), Ms, lam)))
    return(list(w = pesos(G, metodo), G = G))
  }
  W <- sapply(Ms, pesos, m = metodo)
  g <- exp(as.vector(log(W) %*% lam)); list(w = g / sum(g), G = NULL)
}

cat("1. Pesos e consistência\n")
mo <- modelo(Ms); n <- length(mo$w)
if (agg == "AIP") {
  conf("Pesos do grupo (AIP)", J$results$pesos, mo$w)
  for (e in seq_along(Ms)) {
    cr <- J$results$CR_individuais[[e]]
    if (!is.null(cr)) conf(paste("CR de", J$matrices[[e]]$especialista), cr, cr_of(Ms[[e]], pesos(Ms[[e]], metodo), ri))
  }
} else {
  G <- mo$G; lm <- lam_max(G, mo$w)
  conf("Pesos usados no modelo", J$results$pesos_usados, mo$w)
  conf("Pesos pelo autovetor principal", J$results$pesos_EV, w_ev(G))
  conf("Pesos pela média geométrica (RGMM)", J$results$pesos_RGMM, w_geo(G))
  conf("Pesos pela média aritmética", J$results$pesos_aritmetica, w_ari(G))
  conf("Lambda max", J$results$lambda_max, lm)
  conf("Índice de consistência (CI)", J$results$CI, (lm - n) / (n - 1))
  if (!is.null(J$results$CR)) conf("Razão de consistência (CR)", J$results$CR, cr_of(G, mo$w, ri))
  if (n > 2) conf("Índice de consistência geométrico (GCI)", J$results$GCI, gci(G))
}
for (cri in J$criteria) if (!is.null(cri$classes)) {
  conf(paste("Pesos locais das classes de", cri$nome), cri$classes$resultado$pesos_locais, pesos(matriz(cri$classes$matriz), metodo))
}

# ---------------------------------------------------------------- seleção de variáveis
S <- J$selecao_variaveis
selecao <- function(x, rho, th_rho, th_vif, manter) {
  vif <- function(d) diag(solve(cor(d)))
  keep <- colnames(x); bloq <- character(0)
  repeat {
    r <- abs(rho[keep, keep, drop = FALSE]); r[lower.tri(r, diag = TRUE)] <- 0
    for (pr in bloq) { ab <- strsplit(pr, "|", fixed = TRUE)[[1]]; if (all(ab %in% keep)) r[ab[1], ab[2]] <- 0 }
    if (max(r) <= th_rho) break
    ij <- which(r == max(r), arr.ind = TRUE)[1, ]
    a <- rownames(r)[ij[1]]; b <- colnames(r)[ij[2]]
    if (a %in% manter && b %in% manter) { bloq <- c(bloq, paste(a, b, sep = "|")); next }
    v <- vif(x[, keep, drop = FALSE])
    sai <- if (a %in% manter) b else if (b %in% manter) a else if (abs(v[a] - v[b]) > 1e-9) {
      if (v[a] > v[b]) a else b
    } else {
      ma <- mean(abs(rho[a, setdiff(keep, a)])); mb <- mean(abs(rho[b, setdiff(keep, b)]))
      if (ma > mb + 1e-12) a else b
    }
    keep <- setdiff(keep, sai)
  }
  repeat {
    if (length(keep) < 2) break
    v <- vif(x[, keep, drop = FALSE])
    if (max(v) <= th_vif) break
    cand <- v[!(names(v) %in% manter) & v > th_vif]
    if (!length(cand)) break
    keep <- setdiff(keep, names(which.max(cand)))
  }
  keep
}
if (!is.null(S) && !is.na(arq_pontos) && file.exists(arq_pontos)) {
  cat("\n2. Seleção de variáveis\n")
  dados <- read.csv(arq_pontos, sep = sep_csv, dec = dec_csv, check.names = FALSE)
  vars <- unlist(S$labels)
  x <- na.omit(dados[, vars])
  conf("Número de pontos completos", S$n, nrow(x), 0)
  rho <- cor(x, method = "spearman")
  conf("Matriz de correlação de Spearman", mat(S$rho), rho, 1e-9)
  p <- matrix(0, length(vars), length(vars))
  for (i in seq_along(vars)) for (j in seq_along(vars)) if (i != j)
    p[i, j] <- suppressWarnings(cor.test(x[[i]], x[[j]], method = "spearman", exact = FALSE)$p.value)
  conf("Valores-p de Spearman (aproximação t)", mat(S$p), p, 1e-6)
  v0 <- tryCatch(diag(solve(cor(x))), error = function(e) rep(NA, length(vars)))
  conf("VIF inicial de cada variável (tolerância relativa)", vecn(S$vif0), v0, 1e-6 * pmax(1, abs(v0)))
  manter <- vars[vapply(S$forced, isTRUE, TRUE)]
  keep_app <- vars[vec(S$keep) + 1]
  keep_R <- selecao(x, rho, S$thrR, S$thrV, manter)
  cat("  aceitas pelo app:", paste(keep_app, collapse = ", "), "\n  aceitas pelo R:  ", paste(keep_R, collapse = ", "), "\n")
  conf("Mesmo conjunto de variáveis aceitas", 0, if (setequal(keep_R, keep_app)) 0 else 1, 0)
  if (length(keep_R) > 1) { vf <- diag(solve(cor(x[, keep_app, drop = FALSE]))); conf("VIF final das variáveis aceitas", vecn(S$vifF)[vec(S$keep) + 1], vf, 1e-6 * pmax(1, abs(vf))) }
  if (requireNamespace("usdm", quietly = TRUE)) {
    u <- tryCatch({
      kp <- if (length(manter)) manter else NULL
      v1 <- usdm::vifcor(x, th = S$thrR, method = "spearman", keep = kp)
      rest <- setdiff(vars, v1@excluded)
      v2 <- usdm::vifstep(x[, rest, drop = FALSE], th = S$thrV, keep = kp)
      setdiff(rest, v2@excluded)
    }, error = function(e) { cat("  usdm não rodou com estes argumentos:", conditionMessage(e), "\n"); NULL })
    if (!is.null(u)) {
      cat("  aceitas pelo usdm:", paste(u, collapse = ", "), "\n")
      conf("Mesmo conjunto do usdm::vifcor + vifstep (informativo)", 0, if (setequal(u, keep_app)) 0 else 1, 0)
    }
  }
}

# ---------------------------------------------------------------- Sobol
# Mesmos estimadores do app (Saltelli et al., 2010; Jansen, 1999), saída centrada,
# índices agregados ponderados pela variância de cada saída. Amostras do R, então
# a comparação é feita dentro do erro de Monte Carlo (máx. de 0,03 e 2 × IC do app).
sobol_R <- function(ev, k, N, seed) {
  set.seed(seed)
  A <- matrix(runif(N * k), N, k); B <- matrix(runif(N * k), N, k)
  fA <- ev(A); fB <- ev(B)
  ABi <- function(i) { AB <- A; AB[, i] <- B[, i]; ev(AB) }
  sAB <- 0; for (i in seq_len(k)) sAB <- sAB + colSums(ABi(i))
  c0 <- (colSums(fA) + colSums(fB) + sAB) / (N * (k + 2))
  m <- (colSums(fA) + colSums(fB)) / (2 * N)
  V <- (colSums(fA^2) + colSums(fB^2)) / (2 * N) - m^2
  S1 <- ST <- numeric(k)
  for (i in seq_len(k)) {
    d <- ABi(i) - fA
    S1[i] <- sum(colMeans(sweep(fB, 2, c0) * d)); ST[i] <- sum(colMeans(d^2)) / 2
  }
  list(S = S1 / sum(V), ST = ST / sum(V))
}
SC <- c(1/9, 1/8, 1/7, 1/6, 1/5, 1/4, 1/3, 1/2, 1, 2:9); LS <- log(SC)
pos_of <- function(v) {
  l <- log(v); if (l <= LS[1]) return(0); if (l >= LS[17]) return(16)
  t <- max(which(LS <= l)); (t - 1) + (l - LS[t]) / (LS[t + 1] - LS[t])
}
val_at <- function(p) { p <- min(16, max(0, p)); t <- min(15, floor(p)); fr <- p - t; exp(LS[t + 1] + fr * (LS[t + 2] - LS[t + 1])) }

SA <- J$sobol$A
if (!is.null(SA)) {
  cat("\n3. Sobol: julgamentos → pesos (pode levar alguns minutos)\n")
  pares <- do.call(rbind, lapply(SA$pares, function(p) vec(p) + 1))
  pos <- lapply(Ms, function(M) apply(pares, 1, function(ij) pos_of(M[ij[1], ij[2]])))
  f_A <- function(u) {
    Mp <- lapply(seq_along(Ms), function(e) {
      M <- Ms[[e]]
      for (f in seq_len(nrow(pares))) {
        v <- val_at(pos[[e]][f] + (2 * u[f] - 1) * SA$steps)
        M[pares[f, 1], pares[f, 2]] <- v; M[pares[f, 2], pares[f, 1]] <- 1 / v
      }
      M
    })
    modelo(Mp)$w
  }
  evA <- function(U) t(apply(U, 1, f_A))
  rA <- sobol_R(evA, nrow(pares), N_sobol, 1)
  conf("Sobol (julgamentos): índices totais S_T", SA$STagg, rA$ST, pmax(0.03, 2 * vec(SA$STaggCI)))
  conf("Sobol (julgamentos): índices de primeira ordem S", SA$Sagg, rA$S, pmax(0.03, 2 * vec(SA$SaggCI)))
}
SB <- J$sobol$B
if (!is.null(SB) && !is.na(arq_fuzzy) && file.exists(arq_fuzzy)) {
  cat("\n4. Sobol espacial: pesos → índice nos pontos\n")
  fz <- read.csv(arq_fuzzy, sep = sep_csv, dec = dec_csv, check.names = FALSE)
  Z <- as.matrix(fz[vec(SB$linhas), unlist(SB$colunas)])
  conf("Número de pontos usados", SB$nPontos, nrow(Z), 0)
  lo <- vec(SB$lo); hi <- vec(SB$hi)
  evB <- function(U) { W <- sweep(sweep(U, 2, hi - lo, "*"), 2, lo, "+"); W <- W / rowSums(W); W %*% t(Z) }
  rB <- sobol_R(evB, ncol(Z), N_sobol, 2)
  conf("Sobol (pesos): índices totais S_T", SB$STagg, rB$ST, pmax(0.03, 2 * vec(SB$STaggCI)))
  conf("Sobol (pesos): índices de primeira ordem S", SB$Sagg, rB$S, pmax(0.03, 2 * vec(SB$SaggCI)))
}

# ---------------------------------------------------------------- resumo
cat("\nResumo\n")
res <- data.frame(item = itens, max_diferenca = signif(difs, 3), tolerancia = signif(tols, 3),
                  resultado = ifelse(is.na(oks), "não comparável", ifelse(oks, "aprovado", "FALHOU")))
print(res, row.names = FALSE, right = FALSE)
cat(sprintf("\n%d de %d itens aprovados.\n", sum(oks, na.rm = TRUE), length(oks)))
print(sessionInfo())
sink()
