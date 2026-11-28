# Métodos implementados no AHP Auditor 2.2.0

Este documento descreve cada algoritmo do app, com a fórmula usada e a referência. Ele serve para a seção de métodos e para a banca ou os revisores auditarem o código (`index.html`, bloco `<script>`).

## 1. Seleção de variáveis

- **Correlação de Spearman (ρ):** correlação de Pearson entre os postos, com postos médios para empates, igual a `cor(x, method = "spearman")` no R (Spearman, 1904).
- **Valor-p:** bicaudal, pela aproximação t de Student com n − 2 graus de liberdade, igual a `cor.test(..., method = "spearman", exact = FALSE)`. A estatística é t = ρ·√[(n − 2)/(1 − ρ²)], e a distribuição t é calculada pela função beta incompleta regularizada.
- **VIF:** VIF<sub>j</sub> = 1/(1 − R²<sub>j</sub>), calculado como a diagonal da inversa da matriz de correlação de Pearson dos valores originais. É igual a `car::vif` e `usdm::vif` (O'Brien, 2007).
- **Seleção iterativa (Naimi et al., 2014):**
  1. Enquanto houver um par com |ρ| acima do limiar, remove-se do par mais correlacionado a variável de maior VIF. Se os VIF empatam, sai a de maior |ρ| médio com as demais.
  2. Depois, remove-se iterativamente a variável de maior VIF até que todas fiquem abaixo do limiar.
  3. Variáveis marcadas como "manter" nunca são removidas, e a decisão fica registrada.

## 2. AHP

- **Matriz:** escala fundamental de Saaty (1/9 a 9), com a<sub>ii</sub> = 1 e a<sub>ji</sub> = 1/a<sub>ij</sub> (Saaty, 1980).
- **Pesos:**
  - **Autovetor principal**, pelo método das potências, w<sup>(k+1)</sup> = A·w<sup>(k)</sup>/‖A·w<sup>(k)</sup>‖₁, com tolerância de 10⁻¹² e no máximo 1000 iterações (Saaty, 2003).
  - **Média geométrica das linhas (RGMM)** (Crawford e Williams, 1985).
  - **Média aritmética das linhas da matriz normalizada.**
- **Consistência:**
  - λ<sub>max</sub> = média de (A·w)<sub>i</sub>/w<sub>i</sub>; CI = (λ<sub>max</sub> − n)/(n − 1); CR = CI/RI<sub>n</sub>.
  - O RI vem de Saaty (1980) ou de Alonso e Lamata (2006).
  - Limiares de CR: 0,05 (n = 3), 0,08 (n = 4) e 0,10 (n ≥ 5) (Saaty, 1994).
- **GCI:** (2/((n − 1)(n − 2))) · Σ<sub>i<j</sub> ln²(a<sub>ij</sub>w<sub>j</sub>/w<sub>i</sub>), com limiares 0,31, 0,35 e 0,37 (Aguarón e Moreno-Jiménez, 2003).
- **Inconsistência local:** δ<sub>ij</sub> = |ln(a<sub>ij</sub>w<sub>j</sub>/w<sub>i</sub>)|. A sugestão de revisão é w<sub>i</sub>/w<sub>j</sub> arredondado para o valor mais próximo da escala. O app também detecta ciclos de preferência (A > B > C > A).
- **Grupo** (Forman e Peniwati, 1998):
  - **AIJ:** média geométrica ponderada das matrizes.
  - **AIP:** média geométrica ponderada dos vetores de pesos, renormalizada.
- **Classes:** peso global = peso do critério × peso local da classe. A nota de reclassificação é o peso local dividido pelo maior peso local.

## 3. Incerteza e sensibilidade

- **Monte Carlo:** cada julgamento é deslocado ±k posições na escala, por sorteio uniforme discreto com semente fixa (gerador mulberry32). O app reporta a média, o desvio-padrão, o IC 95% por percentis e a probabilidade de manter a posição no ranking.
- **OAT** (Chen et al., 2010): w′<sub>m</sub> = w<sub>m</sub>(1 + pc); w′<sub>i</sub> = (1 − w′<sub>m</sub>)·w<sub>i</sub>/(1 − w<sub>m</sub>). O app também calcula o limiar de inversão do ranking.
- **Sobol** (Sobol', 2001):
  - **Desenho amostral:** matrizes A e B (N × k, uniformes em [0, 1]) e A<sub>B</sub><sup>(i)</sup>, que é A com a coluna i de B. São N·(k + 2) avaliações do modelo.
  - **Primeira ordem** (Saltelli et al., 2010): S<sub>i</sub> = (1/N) Σ [f(B) − c]·[f(A<sub>B</sub><sup>(i)</sup>) − f(A)] / V(Y), em que c é a média de todas as avaliações (saída centrada, como no SALib).
  - **Total** (Jansen, 1999): S<sub>Ti</sub> = (1/2N) Σ [f(A) − f(A<sub>B</sub><sup>(i)</sup>)]² / V(Y).
  - **V(Y):** variância das avaliações de A e B.
  - **Saídas múltiplas:** os índices são agregados por Σ<sub>o</sub> V<sub>o</sub>S<sub>i,o</sub> / Σ<sub>o</sub> V<sub>o</sub> (Gamboa et al., 2013).
  - **IC 95%:** médias de 16 lotes, com t de Student (15 graus de liberdade).
  - **Convergência:** maior diferença entre as estimativas com N/2 e com N amostras.
  - **Modo julgamentos → pesos:** fator = deslocamento contínuo de cada julgamento em ±k posições, com interpolação logarítmica entre os valores da escala. Saídas = pesos e CR.
  - **Modo pesos → índice nos pontos** (Ligmann-Zielinska e Jankowski, 2014; Feizizadeh et al., 2014): fator = cada peso, uniforme na faixa escolhida e renormalizado para somar 1. Saída = Σ w·z em cada ponto (z = valor fuzzificado).

## 4. Validação

- **Curva ROC e AUC** pela regra do trapézio, com IC 95% de Hanley e McNeil (1982).
- **Limiar ótimo** pelo índice de Youden.
- **Razão de frequência por classe:** % de ocorrências dividido pela % de pontos de fundo.

## 5. Verificação

| Conferência | Como | Resultado |
|---|---|---|
| Testes internos (17) | Rodam ao abrir o app: casos de AHP com resultado conhecido, matriz identidade, matriz consistente, AIJ, transitividade, Monte Carlo reprodutível, ROC, Spearman e VIF de referência, Ishigami e modelo aditivo para Sobol, JSON | 17/17 aprovados |
| Python (`tests/conferencia.py`) | NumPy, SciPy, statsmodels e SALib sobre o JSON exportado | 19/19 itens aprovados no projeto de exemplo; grupos AIJ e AIP também conferidos |
| Estimadores de Sobol | Mesmas amostras analisadas pelo app e pelo SALib | Diferença máxima < 10⁻¹⁴ |
| R no RStudio (`tests/Teste_RStudio.R`) | R 4.5.1 base, dados de teste gerados por fórmulas determinísticas idênticas às do app, 27/11/2026 | **17/17 aprovados**: diferenças de 10⁻¹⁴ a 10⁻¹¹ nos cálculos determinísticos; Sobol dentro do erro de Monte Carlo |
| R (`tests/conferencia.R`) | R base + jsonlite (+ usdm, opcional), sobre o JSON de um projeto real | Rodar com os dados da pesquisa e anexar `conferencia_R.txt` |

### Resultado da conferência no RStudio (R 4.5.1, 27/11/2026)

| Item | Maior diferença app × R | Tolerância |
|---|---|---|
| Pesos pelo autovetor principal | 4,23 × 10⁻¹³ | 10⁻⁶ |
| Pesos pela média geométrica | 2,17 × 10⁻¹³ | 10⁻⁶ |
| Pesos pela média aritmética | 3,85 × 10⁻¹³ | 10⁻⁶ |
| λmax | 1,75 × 10⁻¹² | 10⁻⁶ |
| CI | 3,79 × 10⁻¹⁴ | 10⁻⁶ |
| CR | 1,62 × 10⁻¹⁴ | 10⁻⁶ |
| GCI | 2,65 × 10⁻¹⁴ | 10⁻⁶ |
| Pesos das classes | 3,31 × 10⁻¹³ | 10⁻⁶ |
| Correlação de Spearman (21 pares) | 4,95 × 10⁻¹³ | 10⁻⁹ |
| Valores-p de Spearman | 4,41 × 10⁻¹³ | 10⁻⁹ |
| VIF inicial | 3,86 × 10⁻¹¹ | relativa, 10⁻⁶ |
| Variáveis aceitas | idênticas (Declividade, Dist_drenagem, Precipitacao, NDVI) | — |
| VIF final | 4,87 × 10⁻¹² | relativa, 10⁻⁶ |
| Sobol julgamentos → pesos (S_T / S) | 0,037 / 0,014 | 0,061 / 0,080 |
| Sobol pesos → índice (S_T / S) | 0,019 / 0,016 | 0,048 / 0,068 |

Os índices de Sobol usam amostras aleatórias diferentes no app e no R, então a comparação é feita dentro do erro de Monte Carlo (o maior entre 0,03 e duas vezes o IC 95% do app).

![Saída da conferência no RStudio](prints/conferencia-rstudio.jpg)

## Referências

AGUARÓN, J.; MORENO-JIMÉNEZ, J. M. The geometric consistency index: approximated thresholds. *European Journal of Operational Research*, v. 147, n. 1, p. 137–145, 2003.

ALONSO, J. A.; LAMATA, M. T. Consistency in the analytic hierarchy process: a new approach. *International Journal of Uncertainty, Fuzziness and Knowledge-Based Systems*, v. 14, n. 4, p. 445–459, 2006.

CHEN, Y.; YU, J.; KHAN, S. Spatial sensitivity analysis of multi-criteria weights in GIS-based land suitability evaluation. *Environmental Modelling & Software*, v. 25, n. 12, p. 1582–1591, 2010.

CRAWFORD, G.; WILLIAMS, C. A note on the analysis of subjective judgment matrices. *Journal of Mathematical Psychology*, v. 29, n. 4, p. 387–405, 1985.

FEIZIZADEH, B.; JANKOWSKI, P.; BLASCHKE, T. A GIS based spatially-explicit sensitivity and uncertainty analysis approach for multi-criteria decision analysis. *Computers & Geosciences*, v. 64, p. 81–95, 2014.

FORMAN, E.; PENIWATI, K. Aggregating individual judgments and priorities with the analytic hierarchy process. *European Journal of Operational Research*, v. 108, n. 1, p. 165–169, 1998.

GAMBOA, F. et al. Sensitivity indices for multivariate outputs. *Comptes Rendus Mathématique*, v. 351, n. 7–8, p. 307–310, 2013.

HANLEY, J. A.; McNEIL, B. J. The meaning and use of the area under a receiver operating characteristic (ROC) curve. *Radiology*, v. 143, n. 1, p. 29–36, 1982.

JANSEN, M. J. W. Analysis of variance designs for model output. *Computer Physics Communications*, v. 117, n. 1–2, p. 35–43, 1999.

LIGMANN-ZIELINSKA, A.; JANKOWSKI, P. Spatially-explicit integrated uncertainty and sensitivity analysis of criteria weights in multicriteria land suitability evaluation. *Environmental Modelling & Software*, v. 57, p. 235–247, 2014.

NAIMI, B. et al. Where is positional uncertainty a problem for species distribution modelling? *Ecography*, v. 37, n. 2, p. 191–203, 2014.

O'BRIEN, R. M. A caution regarding rules of thumb for variance inflation factors. *Quality & Quantity*, v. 41, n. 5, p. 673–690, 2007.

SAATY, T. L. *The analytic hierarchy process*. New York: McGraw-Hill, 1980.

SAATY, T. L. How to make a decision: the analytic hierarchy process. *Interfaces*, v. 24, n. 6, p. 19–43, 1994.

SAATY, T. L. Decision-making with the AHP: why is the principal eigenvector necessary. *European Journal of Operational Research*, v. 145, n. 1, p. 85–91, 2003.

SALTELLI, A. et al. Variance based sensitivity analysis of model output: design and estimator for the total sensitivity index. *Computer Physics Communications*, v. 181, n. 2, p. 259–270, 2010.

SALTELLI, A.; ANNONI, P. How to avoid a perfunctory sensitivity analysis. *Environmental Modelling & Software*, v. 25, n. 12, p. 1508–1517, 2010.

SOBOL', I. M. Global sensitivity indices for nonlinear mathematical models and their Monte Carlo estimates. *Mathematics and Computers in Simulation*, v. 55, n. 1–3, p. 271–280, 2001.

SPEARMAN, C. The proof and measurement of association between two things. *American Journal of Psychology*, v. 15, n. 1, p. 72–101, 1904.

Confira volume e páginas no DOI de cada obra antes de citar.
