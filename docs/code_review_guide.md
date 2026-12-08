# Human code review guide

Use this guide to trace one ModelID and one gene from the raw files to the final figure, then explain what each analysis can support. Sections III and IV of the BIOM 5350 specifications emphasize readable rationale, reproducible execution, and the student's understanding of AI-assisted work. The approval references below refer to decisions recorded in the [decision log](../decision_log.md). The code and documentation were prepared with AI assistance. The [guided-review entry](../decision_log.md#december-7-2026--student-reported-guided-code-review) records the five core scripts the student reported reviewing.

## 01 — Inspect DepMap

[Script](../R/01_inspect_depmap.R). Takes a wide score matrix, a model-metadata table, and the approved roster. Produces CSV audits, a gene crosswalk, and a model inventory. Follow `read_input`, `id_audit`, `matching_summary`, and `group_labels`. `fread` preserves headers, `%in%` checks IDs in both directions, and `grepl`/ `sub` parse gene headers. The crosswalk uses exact symbols except for CSRP2BP, resolved by Entrez 57325. Model type and disease labels drive provisional QC counts. Duplicate IDs, malformed headers, and ambiguous mappings require attention. An annotation-only ID can simply represent a model without a score row.

- Why is ModelID a safer join key than the cell-line display name?
- How do the mapping and match audits distinguish missing data from an ambiguous identifier?
- Why do the historical QC eligibility categories differ from final analysis eligibility?

## 02 — Process dependency scores

[Script](../R/02_process_dependency.R). Takes raw wide scores, QC inventory and crosswalk, the gene roster, and DLBCL evidence. Produces one row per final model in the assignment CSV and one row per model–gene in the long CSV. The descriptive tables contain one row per gene and malignancy. Follow the manifest check, `identity` join, `cohort` filter, and `melt` and `merge` calls. Approved D02 limits the analysis to five malignancies with confirmed screened cell lines and adds the four reviewed DLBCL candidates by ModelID, RRID, and OncoTree code. `median` and `IQR` use observed scores, while missing scores remain NA. Wrong-release files, a nonunique crosswalk, or evidence keys that disagree stop processing.

- Trace one of the four reassigned DLBCL lines and explain why the other ambiguous lymphoma labels stay outside the cohort.
- Why must reshaping retain one row per model–gene even when the score is missing?
- What do a more negative Chronos score and the fraction of observed scores below −0.5 describe?

## 03 — Plot descriptive results

[Script](../R/03_plot_descriptive.R). Takes the cohort, group descriptive table, and long scores. Exports Figures 1–3 and the counts and heatmap CSVs. Review `uniqueN` for Figure 1, `fill_limits` and `scale_fill_gradientn` for Figure 2, and `geom_boxplot`/ `position_jitter` for Figure 3. The approved approach uses original score units and common axes. Misreading gray NA as zero or interpreting jitter as variation in the scores would distort the figure.

- How do the count, median tile and individual point differ as units of display?
- What does the reference line near −1 represent, and why is it distinct from the operational −0.5 cutoff?

## 04 — Inference and broad dependency

[Script](../R/04_inference.R). Takes the long table and descriptive cohort counts. Outputs 37 omnibus rows, 370 pairwise rows, and a per-gene threshold table and subset. In the gene loop, `kruskal.test` compares rank distributions. `combn` lists all group pairs for two-sided `wilcox.test` using the normal approximation and continuity correction. `p.adjust` applies BH separately within the two approved families. Groups with fewer than 10 observations are ineligible for that gene's test. Tests can also be undefined at constant scores. The threshold block compares all five unit-scale medians strictly against each of −0.3, −0.5 and −0.7. An unavailable cohort median leaves the broad classification undefined.

- Why can an omnibus rank test disagree with the ranking of genes by median range?
- In a pairwise row, what does a negative median(A) minus median(B) mean, and which p-values enter its BH family?
- Why can a gene pass the −0.5 broad criterion and fail at −0.7 without any change in the data?

## 05 — Plot statistical results

[Script](../R/05_plot_statistical.R). Reads long scores, descriptive summaries, test results and thresholds. Exports plot-ready CSVs and Figures 2b, 3b, and 4–6. Follow `annotate_rows`, the focused heatmap using `scales::squish`, the FDR scatter, and the pairwise heatmap. The approved 29-gene display subset omits eight genes while inference still covers all 37. Saturation changes color only. Figure 5 assumes at least one significant pair. The selected genes retain nonsignificant contrasts in view.

- How can you distinguish a color-capped median, a zero, and a missing value?
- Why does Figure 5 show ten contrasts per selected gene when fewer are significant?

## 06 — Estimate co-dependency

[Script](../R/06_codependency.R). Takes long scores, cohort assignments and roster metadata. Produces 666 unique gene-pair rows, focused and sensitivity summaries, and plot inputs. Follow `dcast`, `estimate_pair`, `combn`, `with_sensitivity`, and the display matrix. For each pair, both methods use the same finite values: `rank` plus `cor` gives pooled Spearman, and `lm` plus `residuals` removes malignancy-level mean ranks before Pearson correlation. D05 requires at least 30 matched observations for both estimates. Adjustment additionally requires at least five matched observations in each approved malignancy. The conservative partner summaries distinguish within- from between-complex pairs and repeat after jointly excluding ATXN7 and MBIP. Insufficient support or variation can make an estimate undefined. The cluster-display assertion requires a complete finite matrix.

- What does malignancy adjustment remove, and what could still cause a residual correlation?
- Why do self-pairs and mirrored pairs belong in the display but stay out of summary statistics?
- Why are pairwise correlations inappropriate as independent observations for a significance test?

## 07 — Plot co-dependency results

[Script](../R/07_plot_codependency.R). Takes saved matrix, shared-partner, focused-pair and model-level scatter data. Produces both Figure 7 orderings and Figures 8–10. Follow the `ordering` loop, fixed signed `scale_fill_gradient2`, and scatterplot `panel_info`. The clustering order is derived in stage 06 by `hclust` using average linkage and `1 − rho`. A mismatched ordering across axes mislabels the matrix. A cluster provides exploratory pattern evidence and cannot identify a binding interaction.

- How does the annotation-ordered matrix differ from the clustered matrix?
- What is represented by a point in Figure 9 versus Figure 10, and why use the same color scale in both halves of Figure 8?

## 08 — Assemble the report figure

[Script](../R/08_plot_final.R). Takes counts, focused heatmap values, selected model scores, pairwise tests, and focused correlation figure data. Exports the final five-panel PDF and PNG, plus the Panel C numerical input. Follow blocks A–E, especially `annotations`, `brackets` and the `grid` viewports. Panel C imports the two existing global SUPT7L FDRs. Panel B caps only color. Panel E uses adjusted coefficients, and Figure 8 retains the pooled view. The bracket guard stops if either significant comparison is absent.

- Trace one SUPT7L label back to its saved Wilcoxon row. Which values are rounded only for presentation?
- Which panels use model scores, gene-level medians, and gene-pair correlations?

## 09 — Export review tables

[Script](../R/09_export_review_tables.R). Copies five result CSVs from the statistical and co-dependency directories into `review_results/`. Follow `sources`, `file.copy`, and `tools::md5sum`. The approved submission set contains compact copies of existing tables. Missing inputs or changed copy bytes cause failure.

- Where would you find the full gene-by-threshold file or the individual correlations?
- Why verify that each submission copy matches its source?

## Figure 3b helper

[Script](../R/plot_nine_gene_distributions.R). Reads the nine-gene long CSV produced by stage 05 and outputs Figure 3b. Review `y_limits`, `coord_cartesian`, and `grid.layout`. Independent axes allow all panels to show the disease labels with identical y limits. Missing or unexpected gene or malignancy labels fail the input check.

- Why use common limits and ticks across panels?
- What changes when the arrangement or jitter changes, and what stays in the source data?

## Plot style helper

[Script](../R/plot_style.R). Takes a plot or grid grob and a caller-supplied output location, name and size. `ggsave` writes vector PDF and 300 dpi PNG using a shared palette. `system2` calls macOS `sips` only to record raster density. A missing or incompatible graphics device can prevent export or change font rendering.

- Why use the same malignancy palette across figures?
- How do pixel dimensions, density metadata, and vector export differ?

## Master launcher

[Script](../R/run_pipeline.R). Takes the project files and pinned input CSVs. Runs the nine stages with separate `Rscript --vanilla` processes and stops on failure. Review `check_raw`, `stages` and `system2`. Checksums verify raw file identity. The launcher enforces the R version and warns on direct package version differences. Wrong inputs, a missing package, or an incorrect working directory can stop the run.

- Why start a clean process per stage, and how do you know which stage failed?
- What do raw-file checksums establish, and what must still be checked in the generated figures?

## Resolved documentation flags and implementation limitations

The [analysis plan](../analysis_plan.md) and [decision log](../decision_log.md) now separate the historical proposal and QC rules from the approved cohort and completed stages. They explicitly state the sample-size rules for both correlation estimates. The student subsequently reported completing a guided conceptual review of five core scripts. The decision log documents its scope.

- The pair estimator reports unsupported values as NA, but the clustered Figure 7 path requires a full finite matrix. Every pair was estimable in 26Q3. If that changes, a clustering policy would require review.
- Figure 5 requires a significant pair to produce the current display. The verified release yields six significant comparisons across five genes. The plot has no fallback for a release with zero eligible display rows.
- The project has been tested on macOS. It lists direct versions and records session details but does not provide a cross-platform lockfile. Linux and Windows execution and cross-platform output equivalence remain untested. Interpretation, the write-up, and publication remain student tasks.
