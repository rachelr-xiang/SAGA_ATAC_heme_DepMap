# SAGA and ATAC dependencies across hematologic malignancies 

**Rachel Xiang · BIOM 5350 final project submission**

This repository contains DepMap CRISPR knockout gene effects for 37 SAGA/ATAC-associated genes in 94 hematologic cancer cell lines. The R workflow combines cross-malignancy comparisons with exploratory co-dependency analysis.

## Introduction & rationale 

The Spt-Ada-Gcn5 acetyltransferase (SAGA) and ADA-two-A-containing (ATAC) complexes are transcriptional coactivator complexes with distinct subunit compositions but overlapping acetyltransferase machinery. Despite their broad expression across tissue types, functional genomic studies have revealed context-dependent requirements for SAGA components in hematopoiesis and hematologic malignancies. An in vivo CRISPR screen identified the SAGA subunits TADA2B and TAF5L as regulators of hematopoietic lineage commitment (Shankar et al., 2026), and SGF29, a chromatin reader shared between SAGA and ATAC, was identified as a non-oncogenic dependency in acute myeloid leukemia (Barbosa et al., 2024). 

Given the evolutionary conservation of SAGA subunits, broad expression across hematopoietic lineages, and emerging evidence of cell type-specific functional requirements, these observations raise the following questions:

- Do hematologic malignancies exhibit distinct dependencies on individual SAGA and ATAC subunits?
- Do dependent shared SAGA/ATAC subunits exhibit stronger functional associations with SAGA-specific or ATAC-specific subunits? 

I hypothesized that some subunits may represent broad dependencies across hematologic malignancies, whereas others may exhibit malignancy-specific dependencies reflecting cell-specific subunit expression and distinct transcriptional requirements. See the [analysis plan](analysis_plan.md) and [decision log](decision_log.md) for the evolution of the analysis.

## Dataset and cohort selection

The workflow uses **DepMap Public 26Q3** model-level CRISPR Chronos gene effects joined to same-release model annotations by ModelID.  [Chronos method](https://doi.org/10.1186/s13059-021-02540-7)

| Malignancy | Screened cell lines |
| --- | ---: |
| Acute myeloid leukemia (AML), including APL | 32 |
| Diffuse large B-cell lymphoma (DLBCL) | 20 |
| Multiple myeloma (MM) | 19 |
| B-cell acute lymphoblastic leukemia (B-ALL) | 13 |
| Chronic myeloid leukemia (CML) | 10 |
| **Total** | **94** |

The final cohort includes five malignancies with at least 10 confirmed screened cell lines each. Four DLBCL assignments were verified using cell-line identity records. All 37 genes in the approved roster mapped uniquely, including CSRP2BP to KAT14 (Entrez 57325). [Input provenance](docs/depmap_inputs.md) · [Initial QC](docs/initial_qc_26Q3.md) · [DLBCL identity evidence](docs/dlbcl_identity_evidence.csv) · [Gene annotation roster](docs/saga_atac_gene_annotations.md)

## Analysis workflow

The master launcher runs these nine stages in order. Each runs in a separate `Rscript --vanilla` process. To execute a single stage after its prerequisites, prefix the command shown with `Rscript --vanilla`.

| Stage | Script | Purpose |
| --- | --- | --- |
| 1 | `R/01_inspect_depmap.R 26Q3` | Audit raw files, ModelID matches, annotations, and gene identifiers. |
| 2 | `R/02_process_dependency.R` | Finalize the cohort and create long-format scores, missingness counts, and descriptive summaries. |
| 3 | `R/03_plot_descriptive.R` | Generate cohort counts, the 37-gene heatmap, and individual-score distributions. |
| 4 | `R/04_inference.R` | Run Kruskal–Wallis and pairwise Wilcoxon rank-sum tests with separate global Benjamini–Hochberg families and assess broad-dependency thresholds. |
| 5 | `R/05_plot_statistical.R` | Generate refined descriptive and statistical figures with their source tables. |
| 6 | `R/06_codependency.R` | Estimate pooled Spearman and malignancy-adjusted rank correlations and summarize candidate partner sets. |
| 7 | `R/07_plot_codependency.R` | Plot comprehensive matrices, shared-subunit associations, and paired-score distributions. |
| 8 | `R/08_plot_final.R` | Assemble the final A–E figure from saved analysis outputs. |
| 9 | `R/09_export_review_tables.R` | Export five compact review tables as byte-checked copies of their analytical sources. |

Formal comparisons require at least 10 nonmissing scores per gene and malignancy. Both correlation estimates require at least 30 matched observations. The adjusted estimate also requires at least five matched observations per malignancy and correlates residuals after removing malignancy-level mean ranks.

## Results summary

- **Lineage comparisons.** At FDR <0.05, 13 of 37 omnibus tests and six of 370 separately adjusted pairwise comparisons were significant. Multiple myeloma had the most negative median for the five structural subunits highlighted after descriptive review. SUPT7L and TAF6L had significant pairwise contrasts involving myeloma.
- **Broad dependency.** Nine genes had a median Chronos score strictly below −0.5 in all five malignancies. The counts were 15 at −0.3 and six at −0.7. SGF29 passed the −0.5 cutoff across all cohorts and the −0.7 cutoff in three cohorts.
- **Exploratory co-dependency.** Median pooled correlations were 0.368 within SAGA, 0.252 within ATAC, and 0.026 between complexes. The adjusted medians were 0.315, 0.242, and 0.103, respectively. Each of the four shared subunits had a higher median correlation with the selected SAGA partners under both methods. This pattern persisted after excluding ATXN7 and MBIP.

## Final multipanel figure and figure legend

![Final multipanel figure showing cohort sizes, Chronos dependency scores, and SAGA and ATAC co-dependencies](figures/final/26Q3/final_multipanel.png)

[Download the vector PDF](figures/final/26Q3/final_multipanel.pdf)

**A** shows number of screened cell lines per malignancy. **B** shows median Chronos scores for the focused 29-gene roster, in the original score units. **C** shows individual scores and boxplots for TADA2B, TADA2A, and SUPT7L. Brackets mark the two SUPT7L contrasts that passed the global pairwise FDR correction (FDR = 0.034 for each). **D** compares the distributions of pooled and malignancy-adjusted correlations for within- and between-complex gene pairs. **E** shows malignancy-adjusted correlations between four shared subunits and the selected SAGA and ATAC partners. In the figure, an asterisk marks membership in another documented complex and a plus marks an alternative assignment.

## Repository structure

```text
.
├── R/                         # Master launcher, nine stages, and plotting helpers
├── data/
│   ├── raw/                   # Manually downloaded inputs, excluded from Git
│   └── processed/             # Regenerated long-format scores
├── docs/                      # Provenance, gene roster, identity evidence, and verification
├── tables/                    # Regenerated QC, statistical, and plotting tables
├── figures/final/26Q3/        # Final figure, tracked as PDF and PNG
├── review_results/            # Five compact analytical CSVs
├── analysis_plan.md
├── decision_log.md
└── ai_history/prompt_history.md
```

## Main output files

| Output | Location |
| --- | --- |
| Final multipanel figure | [PDF](figures/final/26Q3/final_multipanel.pdf) · [PNG](figures/final/26Q3/final_multipanel.png) |
| Omnibus Kruskal–Wallis results | [CSV](review_results/omnibus_kruskal_wallis.csv) |
| Pairwise Wilcoxon results | [CSV](review_results/pairwise_wilcoxon.csv) |
| Broad-dependency sensitivity summary | [CSV](review_results/broad_dependency_summary.csv) |
| Within- and between-complex correlation summary | [CSV](review_results/within_between_summary.csv) |
| Shared-subunit partner correlation summary | [CSV](review_results/shared_partner_summary.csv) |
| Full regenerated analysis | `data/processed/26Q3/`, `tables/`, and `figures/` |

## Software environment and installation

The launcher requires **R 4.1.2 or newer**. The verified local setup uses Apple Silicon macOS, R 4.1.2, data.table 1.14.2, ggplot2 3.3.5, and scales 1.1.1. The student confirmed that the course CoCalc project uses **Ubuntu 26.04 LTS (x86_64)**, **R 4.5.2**, **data.table 1.18.6.1**, **ggplot2 4.0.3**, and **scales 1.4.0**, and that all three packages load. CoCalc pipeline execution and cross-platform numerical agreement remain unverified. The launcher requires loadable copies of the three packages and warns if their versions differ from the macOS baseline. No dependency lockfile is provided. Allow space for roughly 500 MB of raw inputs and generated outputs, and use a UTF-8 locale.

The macOS export path retains its existing graphics device and uses `sips` for PNG density metadata. Linux explicitly uses R's Cairo PNG device at 300 dpi with physical dimensions set in inches, without an X11 display. Both platforms export vector PDFs. Fonts, image encoding, and PDF metadata can differ across systems. See [R bitmap graphics devices](https://search.r-project.org/R/refmans/grDevices/html/png.html).

### Local macOS setup

Install R **4.1.2** for your system and architecture. The verified setup used Apple Silicon macOS. CRAN lists the [R 4.1.2 Apple Silicon installer](https://cran.r-project.org/bin/macosx/big-sur-arm64/base/). If several R versions are installed, select the correct `Rscript` on your PATH and check it:

```sh
Rscript --version
Rscript --vanilla -e 'for (p in c("data.table", "ggplot2", "scales")) cat(p, as.character(packageVersion(p)), "\n")'
```

To reproduce the verified macOS setup, use the exact versions above. If the packages need to be installed, use a writable R 4.1.2 library. One option from an R 4.1.2 session is the following versioned CRAN installation:

```r
install.packages("remotes", repos = "https://cloud.r-project.org")
remotes::install_version("data.table", "1.14.2", repos = "https://cloud.r-project.org", upgrade = "never")
remotes::install_version("scales", "1.1.1", repos = "https://cloud.r-project.org", upgrade = "never")
remotes::install_version("ggplot2", "3.3.5", repos = "https://cloud.r-project.org", upgrade = "never")
```

Archived packages may need a source build and compatible versions of their dependencies. The [verification record](docs/reproducibility_verification.md) lists the loaded dependency versions for the final figure. There is no package lockfile, and package installation in a fresh R library was outside the verified clean-directory test. See the [versioned installation reference](https://remotes.r-lib.org/reference/install_version.html).

## Clone and run instructions

### Local macOS

Replace `<repository-url>` with the HTTPS clone URL after publication.

```sh
git clone "<repository-url>" biom535-saga-atac
cd biom535-saga-atac
mkdir -p data/raw/DepMap_Public_26Q3
```

Select **DepMap Public 26Q3** on the [official DepMap download page](https://depmap.org/portal/data_page/). Place the two unmodified CSVs at these exact paths:

```text
data/raw/DepMap_Public_26Q3/CRISPRGeneEffect.csv
data/raw/DepMap_Public_26Q3/Model.csv
```

Run from the repository root:

```sh
Rscript --vanilla R/run_pipeline.R
```

The launcher checks the two raw MD5 fingerprints before and after a successful run and stops if a stage fails. Look for “All stages completed,” then open the [final PDF](figures/final/26Q3/final_multipanel.pdf) or [PNG](figures/final/26Q3/final_multipanel.png). After stages 1–7 complete, `Rscript --vanilla R/08_plot_final.R` regenerates just the final display. Reruns can replace generated outputs in the checkout.

### CoCalc with R 4.5.2

For the source-only test archive, upload it to the course project and run `unzip biom535-cocalc-test.zip`, then `cd biom535-cocalc-test` from its parent directory. Use step 2 onward below. The archive includes the launcher, all stages and helpers, the two curated inputs, and data provenance. Add the raw CSVs separately.

1. Open a Terminal in the course project. Replace `<repository-url>` with the public HTTPS URL after publication.

   ```sh
   git clone "<repository-url>" biom535-saga-atac
   cd biom535-saga-atac
   mkdir -p data/raw/DepMap_Public_26Q3
   ```

   CoCalc needs project internet access for cloning. If the course project blocks GitHub, upload a repository ZIP from your computer, extract it in CoCalc, and enter the extracted project root. [CoCalc Git guide](https://doc.cocalc.com/howto/git.html) · [Upload guide](https://doc.cocalc.com/howto/upload.html)

2. Verify that **Rscript** in the Terminal resolves to **R 4.5.2**, even if the notebook already uses that version. Check that the packages load and that the R build has Cairo support.

   ```sh
   command -v Rscript
   Rscript --version
   Rscript --vanilla -e 'stopifnot(getRversion() == "4.5.2", capabilities("cairo")); for (p in c("data.table", "ggplot2", "scales")) { if (!requireNamespace(p, quietly = TRUE)) stop("Missing or unloadable package: ", p); cat(p, as.character(packageVersion(p)), "\n") }'
   ```

   If the Terminal selects a different R version, use the course-provided path or environment for R 4.5.2. If a package is missing, ask the course staff to enable it in the course environment before running. The three reported CoCalc package versions differ from the macOS baseline, so the launcher will emit version warnings. On ggplot2 4.0.3, some legacy line-width or guide arguments may also emit deprecation warnings while retaining their compatibility behavior. Keep the console output and session logs with the run record.

3. In the CoCalc Files view, open the cloned project's `data/raw/DepMap_Public_26Q3/` folder and upload the two original CSVs there. If you already uploaded them elsewhere, locate them from Terminal, then copy the two exact files into that folder. Choose the 26Q3 versions if the search returns multiple copies.

   ```sh
   find "$HOME" -type f \( -name 'CRISPRGeneEffect.csv' -o -name 'Model.csv' \) -print
   ls -lh data/raw/DepMap_Public_26Q3/{CRISPRGeneEffect,Model}.csv
   md5sum data/raw/DepMap_Public_26Q3/{CRISPRGeneEffect,Model}.csv
   ```

   Compare the fingerprints with [input provenance](docs/depmap_inputs.md). The launcher also checks them automatically.

4. From the cloned project root, run the master command and confirm it finishes with “All stages completed.”

   ```sh
   Rscript --vanilla R/run_pipeline.R
   ls -lh figures/final/26Q3/final_multipanel.{pdf,png}
   ```

   Compare the numerical outputs with a separate macOS baseline as described in the [reproducibility record](docs/reproducibility_verification.md#cocalc-comparison-targets). A successful run establishes execution. Cross-platform numerical agreement is a separate check.

## Reproducibility verification

An earlier clean-directory run used the configured macOS R environment and rebuilt the project from its raw inputs and curated source files without pre-existing outputs. The submission run reproduced 47 CSVs, 14 PNGs, 14 PDFs, and eight session logs. PDFs matched after normalizing timestamps. The recorded raw SHA-256 fingerprints matched.

On **December 7, 2026**, Rachel Xiang reported independently completing the full pipeline in macOS Terminal from the **existing project directory**. That execution complements the clean-directory test. [Reproducibility record](docs/reproducibility_verification.md)

## Analytical limitations

Screened cell lines are a selected sample, and cohort sizes are unequal. Kruskal–Wallis and Wilcoxon tests assess rank distributions. Median contrasts describe magnitude and direction. The broad-dependency cutoffs are operational, and the analysis includes no nonhematologic comparator. The 29-gene display roster was selected after descriptive review.

Co-dependency estimates are exploratory and share genes and cell lines. Malignancy adjustment removes group-level mean ranks, while general fitness effects, paralog redundancy, or other complexes may still contribute. These analyses cannot establish physical interactions or causal complex-specific functions. The clustered display requires a finite correlation matrix and the pairwise heatmap requires significant comparisons. Both conditions held for this release.

## AI use and human oversight

AI assisted with code development, debugging, visualization, and documentation. The author defined the scientific scope, selected and supplied the data release, approved the gene roster, cohort and analytical decisions, reviewed the results and figures, and reported completing a guided conceptual review of five core scripts and an independent pipeline execution. [Analysis plan](analysis_plan.md) · [Decision log](decision_log.md) · [Code review guide](docs/code_review_guide.md) · [AI prompt and response history](ai_history/prompt_history.md)

## References

1. Herbst DA, et al. Structure of the human SAGA coactivator complex. Nature Structural & Molecular Biology. 2021. https://doi.org/10.1038/s41594-021-00682-7

2. Wang YL, et al. Human ATAC is a GCN5/PCAF-containing acetylase complex with a novel NC2-like histone fold module that interacts with the TATA-binding protein. Journal of Biological Chemistry. 2008. https://pubmed.ncbi.nlm.nih.gov/18838386/

3. Shankar A, et al. In vivo CRISPR screening identifies SAGA complex members as key regulators of hematopoiesis. Nature Communications. 2026;17:1756. https://doi.org/10.1038/s41467-026-68465-6

4. Barbosa K, et al. Transcriptional control of leukemogenesis by the chromatin reader SGF29. Blood. 2024;143(8):697–712. https://doi.org/10.1182/blood.2023021234

5. Broad Institute. Cancer Dependency Map, DepMap Public 26Q3. 2026. https://depmap.org/portal/

6. Dempster JM, et al. Chronos: a cell population dynamics model of CRISPR experiments that improves inference of gene fitness effects. Genome Biology. 2021;22:343. https://doi.org/10.1186/s13059-021-02540-7

** Additional evidence for subunit assignments is listed in the [gene annotation roster](docs/saga_atac_gene_annotations.md).
