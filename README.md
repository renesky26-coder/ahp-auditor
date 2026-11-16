# AHP Auditor — calculadora AHP auditável para análise multicritério em SIG

Calculadora do **Processo Analítico Hierárquico** (AHP, Saaty) feita para dissertações e artigos: mostra cada etapa do cálculo, confere a consistência dos julgamentos, testa a robustez dos pesos e exporta tudo pronto para QGIS, ArcGIS e Google Earth Engine. O fluxo vai da **seleção de variáveis** (Spearman e VIF) até os **pesos finais** e a **validação** do mapa.

Autor: **Renesky Jean Mary**

**▶ Usar online:** https://renesky26-coder.github.io/ahp-auditor/ (ou baixe o `index.html` e abra no navegador). Os cálculos acontecem no próprio navegador, e os projetos ficam salvos nele.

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
| **07 Validação** | **ROC/AUC** contra pontos de inventário |
| **08 Exportar** | Expressões para QGIS, ArcGIS e GEE; CSV; LaTeX; texto de metodologia em português e inglês (ABNT); JSON de auditoria; figuras para publicação |
| **Especialistas** | Painel com vários especialistas, agregação AIJ/AIP e questionário remoto |
| **Testes** | Casos de referência conferidos até a 4ª casa decimal ao abrir o app |

<p>
<img src="docs/prints/ahp-2-resultados-consistencia.jpg" width="49%" alt="Resultados e consistência">
<img src="docs/prints/ahp-3-monte-carlo.jpg" width="49%" alt="Monte Carlo">
</p>
<p>
<img src="docs/prints/ahp-4-selecao-variaveis-vif.jpg" width="49%" alt="Seleção de variáveis por VIF">
<img src="docs/prints/ahp-5-spearman-vif-graficos.jpg" width="49%" alt="Spearman e VIF">
</p>

## Referências principais

- Saaty, T. L. (1980). *The Analytic Hierarchy Process*. New York: McGraw-Hill.
- Saaty, T. L. (2003). Decision-making with the AHP: why is the principal eigenvector necessary. *European Journal of Operational Research*, 145(1), 85–91.
- Aguarón, J.; Moreno-Jiménez, J. M. (2003). The geometric consistency index: approximated thresholds. *European Journal of Operational Research*, 147(1), 137–145.
- Forman, E.; Peniwati, K. (1998). Aggregating individual judgments and priorities with the analytic hierarchy process. *European Journal of Operational Research*, 108(1), 165–169.
- Chen, Y.; Yu, J.; Khan, S. (2010). Spatial sensitivity analysis of multi-criteria weights in GIS-based land suitability evaluation. *Environmental Modelling & Software*, 25(12), 1582–1591.
- Naimi, B. et al. (2014). Where is positional uncertainty a problem for species distribution modelling? *Ecography*, 37(2), 191–203.

A lista completa está no rodapé do app.

## Licença

[MIT](LICENSE). Se usar em trabalhos acadêmicos, cite o repositório (botão "Cite this repository").
