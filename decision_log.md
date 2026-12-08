# Project decision log

On November 30, 2026, the student established the project scope and then approved the following decisions. Open items require explicit student review. Preserve later revisions with the date and student rationale.

| ID | Approved decision | Student rationale | Open item |
| --- | --- | --- | --- |
| D01 | Use one recent, stable public DepMap release with matching model-level CRISPR Chronos effects and annotations. The student selects and manually downloads it. Restrict the primary cohort to hematologic malignancies and retain pan-cancer inputs. | Release matching keeps annotations and scores consistent. A hematologic primary cohort addresses the biological question while retaining the option of cross-cancer comparisons. | DepMap Public 26Q3 confirmed. Source objects and local fingerprints recorded in [input provenance](docs/depmap_inputs.md). Any secondary comparison design remains open. |
| D02 | Use one cohort for all descriptive, statistical, and co-dependency analyses, with ≥10 confirmed CRISPR-screened cell lines per malignancy. Include AML (all subtypes including APL), B-ALL, CML, multiple myeloma, and DLBCL. DLBCL includes the 16 confirmed NOS lines and any ABC or GCB candidates whose DLBCL identity is confirmed. Exclude T-ALL, ALCL, Burkitt lymphoma, and all other groups below 10 from current analytical outputs. Retain the raw data and annotations. | A consistent cohort reduces interpretation of small-sample results and simplifies presentation in the three-page report. | All four candidates confirmed by RRID-matched Cellosaurus records. See [identity evidence](docs/dlbcl_identity_evidence.csv). |
| D03 | Curate a comprehensive, cited human SAGA/ATAC roster, flag ambiguous membership, and use conservative complex-specific sets for co-dependency. | Shared subunits and participation in other complexes complicate interpretation of gene-level dependencies. Accurate membership helps assess which associations may reflect SAGA, ATAC, or broader functions. | Student approved the annotation table. QC verified the 37 mappings. Evidence flags and proposed partner roles are preserved. |
| D04 | Emphasize continuous Chronos scores, group medians and IQRs, individual distributions, and differences in medians. | Continuous scores preserve the magnitude and heterogeneity of dependency. A consistent operational threshold supports systematic classification, and sensitivity checks assess its influence. | Approved median < −0.5 in all five cohorts, with sensitivity at −0.3 and −0.7. All gene–malignancy medians were available. |
| D05 | On the frozen 94-line cohort, estimate pooled Spearman and malignancy-adjusted rank correlations on identical pairwise complete cases. Require ≥30 matched observations for both estimates. The adjusted estimate additionally requires ≥5 matched observations in each approved malignancy. Report signed effects, sample sizes, and adjusted minus pooled. Use all 37 genes in the comprehensive matrix. Use the approved 9 SAGA, 5 ATAC, and 4 shared candidates for focused summaries. Repeat focused summaries without ATXN7 and MBIP. | Ranking targets monotonic association. Removing per-malignancy rank means helps assess group-composition effects. The reduced roster checks sensitivity to the two context-dependent candidates. | Completed as exploratory. Pairwise estimates sharing genes or models are dependent. No formal correlation testing was approved. |
| D06 | Use Kruskal–Wallis tests with Benjamini–Hochberg FDR across genes, and all planned two-sided pairwise Wilcoxon rank-sum tests, independent of omnibus significance. Apply separate global Benjamini–Hochberg corrections across 37 omnibus and 370 pairwise tests, with FDR <0.05. Report median differences alongside significance. Report gene-specific missingness and exclude gene–malignancy combinations with <10 nonmissing scores from formal comparisons. Co-dependency is exploratory. | Rank-based tests address exploratory distribution comparisons in potentially unequal and non-normal groups. Multiple-testing correction addresses false positives. Effect sizes inform biological relevance. | All planned tests were eligible. Pairwise tests use average ranks, a tie-adjusted normal approximation, and continuity correction. Contrast direction is median(A) minus median(B). |
| D07 | Use local R 4.1.2. Document R and package versions, sessionInfo(), provenance, preprocessing and filtering, reproducible commands, and I/O paths. | The existing environment minimizes setup and compatibility work. Detailed records let another researcher reproduce the analysis. | Obtain approval before any R upgrade or package installation. |

## Historical release and analysis gates

1. The student manually downloaded and confirmed DepMap Public 26Q3 and approved the gene annotation table on November 30, 2026.
2. Initial QC was completed and [documented](docs/initial_qc_26Q3.md). The student approved the five-malignancy cohort and authorized inclusion of confirmed ABC and GCB DLBCL candidates. At that point, downstream work awaited the relevant approvals. The subsequent entries record those approvals and completed stages.

## Superseded cohort rule

The initial proposal prioritized AML, B-ALL, T-ALL, and multiple myeloma. Initial QC used ≥10 screened cell lines for primary comparisons, 5–9 for descriptive comparisons, and fewer than 5 for exclusion from group-level comparisons. The student replaced that rule after reviewing QC. The earlier counts and categories remain in the QC records.

## Descriptive analysis completed

The confirmed cohort comprises AML (32, including APL), DLBCL (20), multiple myeloma (19), B-ALL (13), and CML (10). The DLBCL total includes 16 NOS lines, NU-DUL-1 and RI-1 (ABC), and Farage and KML-1 (GCB). The Cellosaurus record for RI-1 notes an older lymphocytic-type B-cell NHL designation and currently classifies the RRID-matched line as DLBCL ABC type.

The student authorized the descriptive summaries and three figures. All 3,478 model–gene observations were present, so all 185 gene–malignancy combinations reach the 10-observation requirement. At that stage, the −0.5 broad-dependency definition remained provisional. Formal testing, threshold sensitivity, and co-dependency were pending approval.

## Statistical stage approval and completion

The student approved refinements and analysis on the frozen 94-model cohort. The focused roster omits two spliceosomal proteins with strong observed effects and six reported associates for interpretability after descriptive review. All eight remain in the full roster, scores, and both testing families. The expanded distribution figure preserves the original seven-gene version.

The user identified several questions following descriptive review. Those observations are exploratory. The analysis retained the prespecified 37-gene scope and performed no module-level tests. Separate FDR correction controls multiplicity within the two requested families, and the median range and signed differences show effect magnitude alongside statistical results.

Formal lineage comparisons and broad-dependency sensitivity were completed. Co-dependency was still pending at that stage.

## Co-dependency approval and completion

The student approved Figures 7–10 and the focused and comprehensive analyses in D05. Average linkage with distance 1 minus pooled Spearman correlation defines the exploratory clustered display. The analysis used the same 94 verified models throughout, with all 666 unique pairs estimable for both methods. No cohort changes, correlation hypothesis tests, or report drafting were authorized. At that stage, the final report and repository publication were still pending.

## Final display and documentation reconciliation

The approved formal testing, threshold sensitivity, co-dependency analysis, and final display generation are complete for 26Q3. The December 2 documentation reconciliation clarified the existing decisions and implementation limits.

- Figure 7 clustering requires a complete finite correlation matrix. All 666 unique pairs were estimable for 26Q3.
- Figure 5 needs at least one FDR-significant pair and has no fallback for zero qualifying genes. The current results contain six significant pairs across five genes.
- Clean execution was verified on macOS. Linux, Windows, and cross-platform output equivalence remain untested.

At that point, the student's personal code review, scientific write-up, and authorization to publish were pending.

## December 7, 2026 — Student-reported guided code review

The student reported completing a guided conceptual review in a separate ChatGPT conversation covering `01_inspect_depmap.R`, `02_process_dependency.R`, `04_inference.R`, `06_codependency.R`, and `run_pipeline.R`.

The review covered cohort selection, ModelID matching, Chronos interpretation, nonparametric tests, multiple-testing correction, threshold sensitivity, Spearman correlation, malignancy-adjusted rank correlation, co-dependency limitations, and reproducibility. The student reported independently answering conceptual questions and receiving additional explanations on threshold sensitivity, malignancy adjustment, and isolated R sessions.

This entry records the student's account of the guided review. It makes no claim about their exact answers, independent code authorship, or line-by-line review. At that stage, the scientific write-up and authorization to publish were still pending.

## December 7, 2026 — Student-reported independent pipeline execution

The student reported successfully running the master command from the existing project root in macOS Terminal. The [verification record](docs/reproducibility_verification.md#december-7-student-reported-independent-rerun) distinguishes this rerun from the prior clean-directory tests. AI assisted with code development.

## Final publication readiness

The student reported completing the scientific write-up, figure legend, references, and independent pipeline execution. The repository was audited locally for publication. Remote creation and public release await the student’s review of the audit.

## CoCalc runtime requirement

The instructor clarified that the final pipeline must run in CoCalc with R 4.5.2. The launcher now accepts R 4.1.2 for the local macOS workflow and R 4.5.2 for CoCalc. Platform-specific changes are confined to runtime checks and PNG device selection. Scientific decisions and the macOS baseline remain in place. The student's CoCalc execution and the numerical comparison described in the verification record are pending.


## CoCalc test package

The student confirmed the course project's Linux and package versions. The runtime check now accepts R 4.1.2 or newer, and Linux uses explicit physical dimensions and resolution at the Cairo PNG device. The ggplot2 compatibility behavior for existing guides and line sizes was preserved. A source-only test archive was prepared. CoCalc execution and cross-platform comparison remain to be verified by the student's run.
