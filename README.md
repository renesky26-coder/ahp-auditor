# AHP Auditor — calculadora AHP auditável para análise multicritério em SIG

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24616085.svg)](https://doi.org/10.5281/zenodo.24616085)

Calculadora do **Processo Analítico Hierárquico** (AHP, Saaty) feita para dissertações e artigos: mostra cada etapa do cálculo, confere a consistência dos julgamentos, testa a robustez dos pesos e exporta tudo pronto para QGIS, ArcGIS e Google Earth Engine. O fluxo vai da **seleção de variáveis** (Spearman e VIF) até os **pesos finais** e a **validação** do mapa.

Autor: **Renesky Jean Mary** · Versão atual: **2.2.0** ([histórico](CHANGELOG.md)) · [Métodos e fórmulas](docs/metodos.md)

**▶ Usar online:** https://renesky26-coder.github.io/ahp-auditor/ (ou baixe o `index.html` e abra no navegador). Os cálculos acontecem no próprio navegador, e os projetos ficam salvos nele.

**Instalar como aplicativo:** abra o endereço acima no Chrome ou no Edge e clique no ícone de instalar na barra de endereço (ou menu ⋮ → *Transmitir, salvar e compartilhar* → *Instalar*). O AHP Auditor abre em janela própria, ganha ícone no menu Iniciar e funciona offline depois da primeira abertura.

![Julgamentos pareados](docs/prints/ahp-1-julgamentos-pareados.jpg)

## Etapas

| Etapa | O que faz |
|---|---|
| **01 Variáveis** | Correlação de **Spearman** (com valores-p) e **VIF**; seleção iterativa de Naimi et al. (2014), como no pacote `usdm` do R; mapa de calor, gráfico de VIF e script R para reproduzir |
| **02 Critérios** | Critérios de custo ou benefício e a direção de cada raster |
| **03 Julgamentos** | Matriz pareada na escala de Saaty (1/9 a 9), com recíprocos automáticos e leitura do julgamento em texto |
| **04 Classes** | Pesos das classes dentro de cada critério |
| **05 Resultados** | Pesos por autovetor principal, média geométrica ou média aritmética das colunas normalizadas; λmax, CI, **CR** (limiar por n) e GCI; detecção do par mais inconsistente e de julgamentos circulares |
| **06 Incerteza** | **Monte Carlo** (perturbação da escala, IC 95%, estabilidade do ranking) e sensibilidade um-de-cada-vez (Chen et al., 2010) |
| **07 Sensibilidade global** | Índices de **Sobol** de primeira ordem e totais (Saltelli et al., 2010; Jansen, 1999), com IC 95% e convergência: quais julgamentos controlam os pesos e, de forma espacialmente explícita, quais pesos controlam o mapa |
| **08 Validação** | **ROC/AUC** e razão de frequência contra pontos de inventário |
| **09 Exportar** | Expressões para QGIS, ArcGIS e GEE; tabelas de reclassificação; CSV; LaTeX; ABNT; texto de metodologia em português e inglês; JSON de auditoria completo; scripts de conferência em R; figuras para publicação |
| **Especialistas** | Painel com vários especialistas, agregação AIJ/AIP e questionário remoto |
| **Testes** | 17 testes de referência rodam ao abrir o app (AHP, Spearman, VIF, Sobol, ROC, JSON) |
| **Versões** | Versão em uso, histórico e referência ABNT do software; aviso quando um resultado veio de versão anterior |

<p>
<img src="docs/prints/ahp-2-resultados-consistencia.jpg" width="49%" alt="Resultados e consistência">
<img src="docs/prints/ahp-3-monte-carlo.jpg" width="49%" alt="Monte Carlo">
</p>
<p>
<img src="docs/prints/ahp-4-selecao-variaveis-vif.jpg" width="49%" alt="Seleção de variáveis por VIF">
<img src="docs/prints/ahp-5-spearman-vif-graficos.jpg" width="49%" alt="Spearman e VIF">
</p>

## Verificação dos cálculos

Os resultados do app foram conferidos com implementações independentes:

- **Testes internos:** 17 casos com resultado conhecido, incluindo a função de Ishigami para os índices de Sobol, rodam a cada abertura (etapa *Testes*).
- **Python** (`tests/conferencia.py`): NumPy, SciPy, statsmodels e SALib recalculam tudo a partir do JSON de auditoria. No projeto de exemplo, 19 de 19 itens foram aprovados, e os grupos AIJ e AIP também conferem. Nos estimadores de Sobol, app e SALib diferem em menos de 10⁻¹⁴ com as mesmas amostras.
- **R no RStudio** (`tests/Teste_RStudio.R`): no R 4.5.1, **17 de 17 itens aprovados**. As diferenças nos cálculos determinísticos vão de 10⁻¹⁴ a 10⁻¹¹, e o Sobol fica dentro do erro de Monte Carlo ([tabela e print](docs/metodos.md#resultado-da-conferência-no-rstudio-r-451-27112026)).
- **R com os seus dados** (`tests/conferencia.R`, também exportado pelo app já com os dados do projeto): R base + `jsonlite`, com comparação opcional ao pacote `usdm`.

Uso: exporte o **JSON de auditoria** e os CSVs de pontos e rode

```
python tests/conferencia.py auditoria_ahp.json pontos_amostrados.csv pontos_fuzzy.csv
```

ou abra `tests/conferencia.R` no RStudio. A saída vai para o apêndice ou o material suplementar.

## Como citar

Cite a versão usada nos resultados (cada exportação traz o número dela):

> JEAN MARY, Renesky. **AHP Auditor**: calculadora AHP auditável para análise multicritério em SIG. Versão 2.2.0. [S. l.]: Zenodo, 2026. Software. DOI: 10.5281/zenodo.24616086. Disponível em: https://doi.org/10.5281/zenodo.24616086.

Cada versão publicada como *release* recebe um DOI próprio no Zenodo:

| Versão | DOI |
|---|---|
| 2.2.0 | [10.5281/zenodo.24616086](https://doi.org/10.5281/zenodo.24616086) |
| Todas as versões (conceitual) | [10.5281/zenodo.24616085](https://doi.org/10.5281/zenodo.24616085) |

Na dissertação ou no artigo, use o DOI da versão que gerou os resultados; o conceitual serve para citar o software de forma geral.

## Referências principais

- Saaty, T. L. (1980). *The Analytic Hierarchy Process*. New York: McGraw-Hill.
- Saaty, T. L. (2003). Decision-making with the AHP: why is the principal eigenvector necessary. *European Journal of Operational Research*, 145(1), 85–91.
- Aguarón, J.; Moreno-Jiménez, J. M. (2003). The geometric consistency index: approximated thresholds. *European Journal of Operational Research*, 147(1), 137–145.
- Forman, E.; Peniwati, K. (1998). Aggregating individual judgments and priorities with the analytic hierarchy process. *European Journal of Operational Research*, 108(1), 165–169.
- Chen, Y.; Yu, J.; Khan, S. (2010). Spatial sensitivity analysis of multi-criteria weights in GIS-based land suitability evaluation. *Environmental Modelling & Software*, 25(12), 1582–1591.
- Naimi, B. et al. (2014). Where is positional uncertainty a problem for species distribution modelling? *Ecography*, 37(2), 191–203.
- Saltelli, A. et al. (2010). Variance based sensitivity analysis of model output: design and estimator for the total sensitivity index. *Computer Physics Communications*, 181(2), 259–270.
- Saltelli, A.; Annoni, P. (2010). How to avoid a perfunctory sensitivity analysis. *Environmental Modelling & Software*, 25(12), 1508–1517.

A lista completa está em [docs/metodos.md](docs/metodos.md).

## Licença

[MIT](LICENSE). Se usar em trabalhos acadêmicos, cite o repositório (botão "Cite this repository").
