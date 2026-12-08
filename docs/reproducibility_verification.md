# Final display and reproducibility verification

On November 30, 2026, the eight-stage launcher ran successfully under macOS and R 4.1.2 in a new directory containing the R scripts, source documentation, and copies of the two original 26Q3 CSVs. There were no generated tables or figures in that directory at the start. Each stage opened a fresh R session. The existing result directories were kept in place.

| Outputs compared against the project | Count | Outcome |
| --- | ---: | --- |
| CSV | 42 | Byte-identical |
| PNG | 14 | Byte-identical |
| PDF | 14 | Identical after normalizing creation and modification timestamps |
| R session text | 8 | Byte-identical |

The original raw SHA-256 fingerprints still match the [input provenance record](depmap_inputs.md). The final PDF was visually checked at the intended report proportions. The PNG is 2,100 × 2,535 pixels with 300 dpi density in both directions.

## Display choices

Panel C uses TADA2B and TADA2A for the two adaptor distributions and SUPT7L as a structural example with myeloma contrasts. Three stacked distributions preserve readable group labels at the 7-inch figure width. Panel B uses unscaled medians and caps the colors only. Panel D shows both correlation methods and panel E uses adjusted values. The prior figures and their input tables are retained. The pooled shared-partner heatmap remains in Figure 8.

## Portability and version control

At the time of the macOS baseline test, the master required R 4.1.2. It checked direct package availability and warned on version differences. Source files are UTF-8. The launcher and analysis use project-relative paths. The only macOS-specific runtime dependency is the built-in `sips` call for density metadata, which is guarded by an OS check. Other systems require a working R PNG device. The clean-room test was performed on macOS. Font layout, graphics metadata, and numerical or binary identity across operating systems were not verified.

The approved gene roster and DLBCL identity evidence are curated inputs included with the workflow. All generated intermediate tables and figures were rebuilt from them and the two raw inputs. A Git staging dry run confirmed that scripts, workflow documentation, and AI history are eligible, while actual raw inputs, generated artifacts, local R files, and original course Word files are ignored. Repository publication remains pending student review.

## Submission revision

The nine-stage master command was run in a new directory after the layout refinements and the review-table export step were added. Panel C reads both SUPT7L adjusted p-values from the existing pairwise test CSV. Both equal 0.03415599 to eight decimal places. The displayed labels round them to 0.034. The revision did not rerun tests inside the plotting script.

The five compact review tables are copied verbatim from the analytical outputs. The revised PDF and PNG and those five tables are the only substantive generated files eligible for version control. The previous final figure remains in the local archive at `figures/final/26Q3/archive/`.

The submission run reproduced 47 CSVs, 14 PNGs, 14 PDFs, and eight session logs. All original 42 numerical CSVs were byte-identical to the previous clean run, and all five review copies matched their source CSVs. The final PDFs matched the local outputs after normalizing timestamps. Both original raw SHA-256 fingerprints were verified again.

## December 2 code documentation audit

All 12 R files parsed identically to the pre-audit versions with source references omitted. A separate nine-stage run reproduced 47 CSVs, 14 PNGs, 14 PDFs, and eight session logs. The PDFs matched after normalizing timestamp metadata. Original raw SHA-256 fingerprints matched. No analytical code or results changed. The [review guide](code_review_guide.md) records consistency flags and questions for the student's personal review.

## December 7 student-reported independent rerun

The student reported independently running `Rscript --vanilla R/run_pipeline.R` from the existing project root in macOS Terminal on December 7, 2026 and completing the full pipeline successfully. This was a rerun of the existing project. The earlier clean-directory tests separately established that the workflow rebuilt its outputs from raw inputs and curated project files without pre-existing generated outputs. Those tests reused the configured R environment.

The verified final figure session recorded these loaded non-base package versions, including dependencies. This is an environment reference rather than a lockfile.

```text
ggplot2 3.3.5       data.table 1.14.2   scales 1.1.1
magrittr 2.0.2      tidyselect 1.1.1    munsell 0.5.0
colorspace 2.0-2    R6 2.5.1           rlang 1.0.0
fansi 1.0.2         dplyr 1.0.7        gtable 0.3.0
utf8 1.2.2          cli 3.1.1          DBI 1.1.2
withr 2.4.3         ellipsis 0.3.2     digest 0.6.29
assertthat 0.2.1     tibble 3.1.6       lifecycle 1.0.1
crayon 1.4.2        purrr 0.3.4        farver 2.1.0
vctrs 0.3.8         glue 1.6.1         pillar 1.6.5
generics 0.1.1      pkgconfig 2.0.3
```

## R 4.5.2 CoCalc preparation

The course clarified that execution is required in CoCalc with R 4.5.2. At that stage, the launcher accepted R 4.1.2 and R 4.5.2 and took ownership of the version check. Seven redundant stage-level 4.1.2 restrictions were removed. The launcher still requires loadable data.table, ggplot2, and scales and warns on deviations from the verified macOS versions. On Linux it checks for Cairo and uses the native Cairo PNG device to avoid a display server. The macOS PDF and PNG paths, including Darwin-only `sips`, are preserved. No analytical definitions, plot layouts, or checked-in figure files changed.

A fresh nine-stage macOS R 4.1.2 run after these changes reproduced all 47 CSVs and 14 PNGs byte for byte. All 14 PDFs matched after normalizing timestamps.

A newer R or package version can affect parsing, numerical rounding, text rendering, or graphics metadata. Review errors or warnings and retain the session logs. The R 4.5.2 and CoCalc paths remain unverified pending the student's independent CoCalc run.

## CoCalc comparison targets

Keep a separate copy of the verified macOS baseline. The CoCalc run overwrites output files in its checkout, including the five portable copies in `review_results/`. For row-level checks beyond those copies, obtain the macOS generated tables from the verified local run.

| Compare | Keys and values to check |
| --- | --- |
| `tables/descriptive/26Q3/final_cohort_assignments.csv` and `tables/qc/26Q3/gene_mapping_verification.csv` | Exact model membership, disease labels, approved symbols, Entrez IDs, and matrix headers. |
| `data/processed/26Q3/chronos_saga_atac_long.csv` and `tables/descriptive/26Q3/gene_descriptive_statistics.csv` | Model–gene scores and missingness, and gene–malignancy counts, medians, IQRs, and fractions below −0.5. |
| `review_results/omnibus_kruskal_wallis.csv` and `pairwise_wilcoxon.csv` | Gene and contrast keys, test statistics, p-values, adjusted p-values, significance flags, and signed median differences. |
| `review_results/broad_dependency_summary.csv` and `tables/statistical/26Q3/broad_dependency_all_genes.csv` | Exact threshold counts and classifications, plus underlying medians. |
| `tables/codependency/26Q3/all_pairwise_correlations.csv`, `review_results/within_between_summary.csv`, and `review_results/shared_partner_summary.csv` | Gene-pair and summary keys, matched counts, signed pooled and adjusted estimates, and sensitivity summaries. |

Compare by the indicated identifiers rather than relying on row order. Require exact agreement for membership, counts, flags, and missingness. For floating-point values, inspect any differences with a small numerical tolerance such as `1e-8` and investigate meaningful deviations or cutoff crossings. PDF and PNG byte hashes are unsuitable for cross-platform comparison. Check figures visually for the same content, labels, and layout.


## Confirmed CoCalc environment and test archive

The student confirmed Ubuntu 26.04 LTS on x86_64, R 4.5.2, data.table 1.18.6.1, ggplot2 4.0.3, and scales 1.4.0 in the course project. The packages loaded successfully in that environment. This confirms package availability. Pipeline execution and comparison with the macOS baseline remain pending.

The launcher uses a minimum R version of 4.1.2 in place of a patch-version allowlist. The Linux PNG adapter passes inches and 300 dpi explicitly to the base Cairo device so that resolution does not depend on ggplot2's wrapper defaults. macOS retains its existing graphics path. The ggplot2 4.0.3 implementation still translates legacy colorbar sizing/title placement and line-based size aesthetics used here. These calls were retained to avoid changing the verified layouts. Deprecation warnings are possible. Inspect the final legend placement, point and line visibility, and overall PDF and PNG layout in the CoCalc run. [ggplot2 4.0.3 guide compatibility code](https://raw.githubusercontent.com/tidyverse/ggplot2/v4.0.3/R/guide-legend.R) · [ggplot2 4.0.3 device adapter](https://raw.githubusercontent.com/tidyverse/ggplot2/v4.0.3/R/save.R) · [R graphics devices](https://search.r-project.org/R/refmans/grDevices/html/png.html)

The source-only ZIP contains all 12 R files and includes the gene roster and DLBCL assignment evidence required to build the analysis. It omits raw data, generated outputs, and Git metadata. Its quick-start README specifies where to upload the two raw files.

A new minimal-source run under the verified macOS environment reproduced all 47 CSVs and 14 PNGs byte for byte and all 14 PDFs after timestamp normalization. This run used the same scripts and curated inputs as the archive.
