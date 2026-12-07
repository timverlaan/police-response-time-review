# Predictors of Police Response Time: A Scoping Review

[![Article](https://img.shields.io/badge/Crime%20Science-10.1186%2Fs40163--023--00194--3-1f4e79)](https://doi.org/10.1186/s40163-023-00194-3)
[![Preregistration](https://img.shields.io/badge/OSF-hu2e9-blue)](https://osf.io/hu2e9)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](LICENSE)

Data, code and figures for the open-access article:

> Verlaan, T., & Ruiter, S. (2023). Predictors of police response time: a scoping review. *Crime Science*, 12, 19. https://doi.org/10.1186/s40163-023-00194-3

**[Open the interactive Sankey diagram →](https://timverlaan.github.io/police-response-time-review/sankey_prt.html)**

## Contents

| Path | Description |
| --- | --- |
| `data/PRT_coding_v9_10_10_2022.xlsx` | Coded data extraction: every association between a predictor and police response time found in the 39 included studies. Main sheet: `extractions`; list of studies: `included_studies`. |
| `data/overview_search.xlsx` | Search log: results per database and search string, forward and backward citation searches, and eligibility decisions. |
| `data/asreview_query1.xlsx`, `data/asreview_query2.xlsx` | Title and abstract screening results (ASReview) for the two search queries. |
| `data/reliability_coding.xlsx` | Reliability check of coding decisions (whether a mechanism is described, and the function of each variable). |
| `code/interpretations_V2.R` | Summarises the extracted associations by predictor category; writes `output/summary_V2.csv`. |
| `code/sankey.R` | Builds the interactive Sankey diagram. |
| `figures/` | Static Sankey diagram, causal model (DAG) and flow chart of the search and selection process. |
| `sankey_prt.html` | The interactive Sankey diagram linked from the article. |

## Figures

### Sankey diagram

Categories of predictors found in each study, and the component(s) of police response time they were tested against.

![Sankey diagram](figures/sankey_prt.png)

### Causal model (DAG)

An initial causal model of predictor subcategories and police response time.

![DAG](figures/DAG2.png)

### Search and selection

![Flow chart](figures/Flow_chart3.png)

## Reproducing the analyses

Requires R (4.0 or later) and the packages `tidyverse`, `readxl`, `networkD3`, `data.table`, `dplyr`, `tidyr`, `ggplot2` and `htmlwidgets`. `ggsankey` is not on CRAN:

```r
install.packages(c("tidyverse", "readxl", "networkD3", "data.table", "htmlwidgets", "remotes"))
remotes::install_github("davidsjoberg/ggsankey")
```

Run the scripts with the repository root as working directory, for example:

```r
source("code/sankey.R")
source("code/interpretations_V2.R")
```

## Abstract

**Background**: Rapid response is a fundamental policing strategy globally, making police response time a critical performance metric. This scoping review comprehensively maps and evaluates variables predicting police response time.

**Methods**: Our review includes English-language empirical studies with quantitative data linking the outcome variable, police response time, with predictors. We present both narrative and hybrid syntheses, a novel method for intricate quantitative datasets, bridging narrative and meta-analysis.

**Results**: After a meticulous search, screening, and selection process, 39 studies unveiled 630 associations between 122 predictor variables and police response time. We categorize these associations for clarity. Methodological steps and findings are available in this repository.

**Conclusions**: Our conclusions and discussions focus on insights and recommendations for future research, acknowledging the challenge of definitively determining causal factors for police response time. We advocate mechanistic descriptions, emphasizing response time components, standardizing predictors and outcomes, and further exploring reporting time. We also present an initial causal model derived from observed predictor subcategories.

**Keywords**:
police response time; scoping review; predictors; causal model

## Preregistration

The protocol is registered on OSF: https://osf.io/hu2e9

## License

Data, code and figures are licensed under [CC BY 4.0](LICENSE), the same license as the article. Please cite the article when you use them.

## Contact

Tim Verlaan · [timverlaan.github.io](https://timverlaan.github.io)

<sub>This repository was previously named `prt`; the article links to `github.com/timverlaan/prt` and `timverlaan.github.io/prt/sankey_prt.html`, which both redirect here.</sub>
