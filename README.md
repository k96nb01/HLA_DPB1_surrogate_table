# HLA-DPB1 Surrogate Table

A Shiny app that generates a PDF report of HLA-DPB1 surrogate alleles based on functional antibody epitopes.

## Background

DPB1 alleles have three variable regions (at positions 55, 84, and 96/170) that define the major functional antibody epitopes, as described in [Morris et al. (PMID: 39277973)](https://pubmed.ncbi.nlm.nih.gov/39277973/). Many DPB1 alleles are not present on single antigen bead (SAB) panels, making it difficult to determine antibody reactivity. This tool identifies surrogate alleles on the SAB panel that share the same functional epitopes, enabling antibody assessment for alleles not directly represented.

Surrogate matching prioritizes the three primary epitopes (positions 55, 84, and 96/170), then considers four additional hypervariable regions described by [Laux et al. (PMID: 12792509)](https://pubmed.ncbi.nlm.nih.gov/12792509/).

## How it works

1. The app fetches available IPD-IMGT/HLA database versions from GitHub.
2. The user selects a version and clicks "Generate Report".
3. A Quarto document (`report.qmd`) renders a PDF containing a table of all two-field DPB1 alleles with their closest SAB surrogate alleles, ranked by epitope similarity.

## Dependencies

- R packages: `tidyverse`, `immunogenetr`, `HLAtools`, `gt`, `quarto`, `shiny`, `shinythemes`, `withr`, `httr`, `jsonlite`
- [Quarto](https://quarto.org/) (for PDF rendering via Typst)

## Usage

Run the Shiny app locally:

```r
shiny::runApp()
```

Or deploy to Posit Connect / shinyapps.io using the included `manifest.json`.
