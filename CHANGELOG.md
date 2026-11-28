# Histórico de versões

O número da versão segue o padrão MAIOR.MENOR.CORREÇÃO. Cada resultado salvo no app guarda a versão que o calculou, e todas as exportações levam esse carimbo.

## 2.2.0 — 2026-11-27

- Análise de sensibilidade global de Sobol em dois modos:
  - **julgamentos → pesos**: mostra quais comparações pareadas controlam os pesos e o CR;
  - **pesos → índice nos pontos**: abordagem espacialmente explícita, com tabela por ponto para mapear no QGIS.
- Estimadores de Saltelli et al. (2010) e Jansen (1999), saída centrada, IC 95% por médias de lotes e verificação de convergência (N/2 → N). Conferidos com o SALib (diferença < 10⁻¹⁴) e com a função de Ishigami.
- Versão do app carimbada em todas as exportações e em cada resultado salvo, com aviso quando um resultado foi calculado em versão anterior. Nova tela "Versões" com a referência ABNT do software.
- JSON de auditoria completo: inclui a seleção de variáveis, os resultados de Sobol e o estado inteiro do projeto, reimportável sem perdas.
- Script de conferência completa em R (`tests/conferencia.R`) e equivalente em Python (`tests/conferencia.py`), com tolerância relativa para o VIF.
- Conferência no RStudio (R 4.5.1): 17 de 17 itens aprovados (`tests/Teste_RStudio.R`).
- O texto de metodologia passa a descrever a análise de Sobol e a citar o software e a versão.
- Correções: datas no fuso local; etapas inativas ocultas também fora do Claude.
- Instalável como aplicativo (PWA): janela própria, ícone e funcionamento offline na versão do GitHub Pages.
- Registrada no Zenodo: DOI [10.5281/zenodo.24616086](https://doi.org/10.5281/zenodo.24616086). A referência ABNT do app passa a trazer o DOI.

## 2.1.0 — 2026-11-12

- Seleção de variáveis: correlação de Spearman com valores-p, VIF e seleção iterativa de Naimi et al. (2014).
- Mapa de calor de Spearman, gráfico de VIF e script R de reprodução.
- Opção de escala "Fuzzy 0–1 / já na direção certa".
- Primeira publicação no GitHub (16/11/2026). O `CITATION.cff` dessa época dizia 1.0.0, mas o código corresponde a esta versão.

## 2.0.0 — 2026-11-12

- Projetos salvos e navegação por etapas.
- Pesos das classes dentro de cada critério e tabela de reclassificação.
- Monte Carlo, validação ROC/AUC e razão de frequência.
- Questionário remoto para especialistas, metodologia em português e inglês e figuras para publicação.

## 1.1.0 — 2026-11-11

- Matriz pareada de entrada (1/9 a 9) e explicação de custo e benefício.

## 1.0.0 — 2026-11-11

- Sete painéis de auditoria, agregação AIJ/AIP, sensibilidade OAT, exportações para QGIS, GEE, CSV, LaTeX e JSON, testes de referência.
