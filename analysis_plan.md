# SAGA and ATAC dependencies in hematologic cancer cell lines

**Status** — Updated December 7, 2026. Approved decisions, student rationale, and open items are recorded in the [decision log](decision_log.md). The student confirmed DepMap Public 26Q3 and approved the gene annotation table. Initial QC is complete. The student approved the five-malignancy cohort. All four ABC and GCB candidates were confirmed as DLBCL. Cohort finalization, processing, and descriptive figures are complete. Refined figures, formal testing, and broad-dependency threshold sensitivity are complete. The approved exploratory co-dependency analysis is complete. The student reported completing a guided conceptual review of five core scripts. The decision log records its scope. The student reported completing the scientific write-up, figure legend, references, and independent pipeline execution. Public release awaits the student’s review of the local publication audit.

## Research questions

1. Which SAGA subunits show strong fitness dependencies across the sampled hematologic groups, and which have different gene-effect distributions across groups? The approved D02 cohort defines the five groups used for this question. Disease categories are the operational groupings for the lineage-associated question.
2. Across the eligible hematologic models, do the effects of knocking out shared SAGA/ATAC subunits track effects of knocking out SAGA-specific or ATAC-specific subunits? This is a co-dependency question. Shared membership, common fitness programs, and disease composition can all influence correlations. Any attribution to a complex requires interpretation by the student.

## Historical proposal and revisions

The initial proposal prioritized AML, B-ALL, T-ALL, and multiple myeloma. Initial QC used ≥10 screened lines for primary comparisons and 5–9 for descriptive comparisons. After QC, the student replaced that approach with the single five-malignancy cohort in D02. T-ALL was excluded from the analytical outputs. The initial QC inventory and the decision log preserve the earlier categories.

The −0.5 broad-dependency definition was provisional during descriptive review. That stage produced descriptive results before formal testing was authorized. The later D04 and D06 approvals established the final threshold sensitivity and testing plan.

## Inputs and preprocessing

- **D01 approved.** Use model-level CRISPR Chronos gene effects and model metadata from one recent, stable public DepMap release. The student selects and manually downloads the release. Keep the original files intact with pan-cancer rows, and use hematologic malignancies for the primary analysis. See [manual download instructions](docs/depmap_inputs.md). DepMap Public 26Q3 is selected and locally verified. The provenance document records the release-specific source objects, exact filenames, file sizes, checksums, and official release announcement. Matched releases keep model annotations and scores consistent. Retaining pan-cancer inputs allows secondary comparisons if approved.
- **D02 revised and approved after QC.** Use the same five-malignancy cohort for descriptive, statistical, and co-dependency analyses. Each malignancy must have at least 10 confirmed CRISPR-screened cell lines. Include AML (32, including all AML subtypes and APL), B-ALL (13), CML (10), multiple myeloma (19), and DLBCL (20, comprising 16 NOS, two ABC, and two GCB). The four ABC and GCB identities were verified by matching DepMap ModelID, RRID, and OncoTree code to the [curated evidence table](docs/dlbcl_identity_evidence.csv). The current Cellosaurus record for RI-1 classifies it as DLBCL ABC type and also notes an older lymphocytic-type B-cell NHL designation. Exclude T-ALL, ALCL, Burkitt lymphoma, and all other malignancies below 10 from current analytical outputs. Retain their annotations and original data for future analyses. A consistent cohort limits interpretation of small-sample results and simplifies presentation within the three-page report.
- **D03 approved.** Curate a comprehensive human roster with symbols, memberships, modules, other complexes, paralogs or alternatives, and primary literature citations. Flag context-dependent assignments. The student approved the [gene annotation table](docs/saga_atac_gene_annotations.md), including its documented evidence flags. Membership and participation in other complexes affect interpretation. QC verified unique mappings for all 37 entries, including CSRP2BP to KAT14 (Entrez 57325).

## Initial quality control

The [QC script](R/01_inspect_depmap.R) checks both files' dimensions and headers, score column identifiers, missing values, duplicates, ModelID matching, and unmatched IDs in both directions. It inventories original metadata labels and produces provisional cohort counts based on unique matched ModelIDs. It audits missingness without comparing score magnitudes or examining target-gene effects. A model represented in the effect matrix is counted as screened for this stage. The script reports all screened models and separately counts rows with a documented cell line model type. Review unrecognized model types before assigning support categories. Per-gene usable sample sizes are checked in the later approved analysis. Missing values remain missing. See [26Q3 initial QC](docs/initial_qc_26Q3.md) for the counts and release-specific script changes. The QC tables preserve the eligibility categories in effect when QC was run. Apply the revised D02 cohort rule to subsequent analytical outputs. The published Cellosaurus records and exact ModelID, RRID, and subtype codes are retained in the curated evidence table.

## Statistical analysis

- **D04 approved.** Use continuous Chronos scores and summarize medians, IQRs, ranges of cohort medians, and individual model distributions. Define broad hematologic dependency as a median strictly below −0.5 in every approved malignancy. Repeat at −0.3 and −0.7 for all 37 genes and report each threshold's number of qualifying malignancies and whether classification changes. These operational cutoffs assess sensitivity to threshold choice. The analysis does not establish selectivity relative to nonhematologic models.
- **D05 approved.** Use all 37 genes on the frozen 94-model DepMap Public 26Q3 cohort. Require at least 30 matched individual Chronos observations for both pooled Spearman and malignancy-adjusted rank correlations. For the malignancy-adjusted rank correlation, rank each gene on those same complete cases with average ties, fit separate rank regressions on categorical malignancy, and correlate the residuals by Pearson correlation. Only the adjusted estimate additionally requires at least five matched observations in each approved malignancy. Flag inadequate score or residual variation. Report adjustment as adjusted minus pooled. Removing group rank means can help assess sensitivity to malignancy composition. It assumes a pooled residual association and leaves within-group structure, unequal group sizes, and other covariates in play. No correlation p-values or independent-pair inference are used.
- **D06 approved.** For each of the 37 genes, use Kruskal–Wallis across the five approved malignancies, excluding a gene–malignancy combination below 10 observed scores. Use a single Benjamini–Hochberg family of 37 omnibus tests. Kruskal–Wallis tests rank distributions. Use the maximum minus minimum cohort median as a descriptive measure of variation. Perform all 370 planned two-sided pairwise Wilcoxon rank-sum comparisons independently of the omnibus results, subject to the same support rule, with a separate global Benjamini–Hochberg correction. Report FDR <0.05 for both families and preserve every result. Pairwise tests use average ranks for ties, the tie-adjusted normal approximation, and continuity correction. Signed contrasts are median(A) minus median(B), so negative values indicate a more negative median in A. Interpret pairwise and user-identified biological patterns as exploratory. Use no additional module-level tests.

## Descriptive figures and outputs

- Figure 1 counts unique screened ModelIDs from the final cohort table. Malignancies appear from largest to smallest cohort, and that order is reused in Figures 2 and 3.
- Figure 2 shows raw Chronos medians on a shared color scale with zero as the neutral color. Gene rows follow the approved complex memberships and modules. Gray tiles marked NA identify unavailable medians.
- Figure 3 shows boxplots and individual scores for TADA2B, TADA2A, TAF5L, TAF6L, SGF29, KAT2A, and KAT2B, with a common y-axis and approximate reference scores at 0 and −1.
- The long table contains every approved model–gene pair with its original and final labels. Descriptive tables report totals, nonmissing and missing observations, means, medians, IQRs, and the fraction of observed scores strictly below −0.5. This per-cell-line fraction differs from the approved D04 classification, which uses cohort medians. Formal tests were completed in the later D06 stage.
- The report display item was assembled and its regeneration was verified. The scientific write-up remains with the student.

## Refined and statistical figures

- Keep all original figures. Figure 2b shows 29 genes on a shared unscaled median Chronos color scale capped for display at −1 and +0.25. The eight exclusions were chosen after descriptive review for biological interpretability. SF3B3 and SF3B5 have established spliceosomal roles. TBP, HCFC1, UBAP2L, MAP3K7, POLE3, and POLE4 are reported associates or interactors. All 37 remain in the comprehensive heatmap, processed data, descriptive summaries, and formal families. Mark documented memberships in other complexes and alternative assignments.
- Figure 3b preserves the colors and shared scale in a 3 × 3 arrangement. The rows are HAT adaptors and reader, SAGA structural core, and catalytic subunits.
- Figure 4 plots the range of cohort medians against omnibus −log10(FDR). Figure 5 retains all ten signed median differences for the five genes with at least one globally significant pair. Figure 6 shows the number of malignancies meeting each threshold by gene.
- The student's questions about myeloma structural subunits, TADA2B versus TADA2A, SGF29, catalytic and module patterns, and multifunctional proteins are exploratory and were motivated by descriptive review. Gene-effect data alone cannot establish mechanism, interaction, or complex-specific causality. Consider catalytic paralog redundancy and other cellular functions when interpreting patterns.

## Exploratory co-dependency stage

- The focused SAGA candidate set is TADA2B, TADA1, SUPT3H, SUPT7L, SUPT20H, TAF5L, TAF6L, ATXN7, and USP22. The ATAC candidate set is TADA2A, YEATS2, ZZZ3, CSRP2BP (DepMap KAT14), and MBIP. Shared subunits are SGF29, TADA3, KAT2A, and KAT2B.
- Summarize signed correlations for unique SAGA–SAGA, ATAC–ATAC, and SAGA–ATAC pairs. Summarize each shared gene by partner set and report median SAGA minus median ATAC. Use counts, medians, and IQRs for both pooled and adjusted estimates. Repeat after jointly excluding ATXN7 and MBIP for their alternative or additional biological contexts. All 37 genes remain in the comprehensive matrix.
- Figures 7–10 show annotation and average-linkage cluster orders, pooled and adjusted shared-partner tiles, focused pair distributions, and six selected individual-model scatterplots. Clustering uses distance 1 minus pooled Spearman correlation. Roster labels come from the approved annotations. Cluster order is exploratory.
- Correlations sharing genes and cell lines are dependent. General fitness, paralog redundancy, other complexes, and malignancy-associated differences may contribute to the patterns. The analysis cannot determine physical interaction, complex-specific causality, HAT-independent function, or mechanisms of normal hematopoietic differentiation.

## Completed stages and implementation limits

QC, cohort processing, descriptive figures, formal testing, threshold sensitivity, exploratory co-dependency, and final display generation are complete for 26Q3.

- The Figure 7 clustering path requires a complete finite correlation matrix. Pair-level estimates can be unavailable, but all 666 unique pairs were estimable for this release.
- Figure 5 displays genes with at least one FDR-significant pairwise comparison. The current plotting code has no fallback for zero qualifying genes. The verified release has six significant comparisons across five genes.
- Clean pipeline execution and figure regeneration were verified on macOS. Linux and Windows execution and cross-platform output equivalence remain untested. See the [verification record](docs/reproducibility_verification.md).

## Reproduction and submission

- The implemented R workflow locates pinned, manually downloaded public inputs, checks and preprocesses data, generates QC, runs the approved analyses, and writes the final tables and figures. Keep outputs rebuildable from a clean checkout using project-relative paths and explicit commands. Record input checksums where practical, R and package versions, and seeds for stochastic steps. Respect the course's 50 GB CoCalc storage limit if using CoCalc.
- Deliver a public, cloneable GitHub repository with readable stepwise code and a README describing its layout, data provenance, prerequisites, and commands. Verify that a clean checkout reproduces the report's display item. The student should be able to explain and verify every analysis step.
- Write a report of at most three pages with at least 11-point font and 0.75-inch margins. Include introduction and rationale, methods and access details, results and student interpretation, and a display item within the page limit. References are outside the limit. The course permits a separate appendix documenting how the student's understanding developed.
- Include the implementation plan and AI prompt and chat history in the repository. The course requires both when AI is used and specifies a failing grade if they are omitted.

## Local environment and provenance

**D07 approved.** Use the existing Apple Silicon R 4.1.2 environment to minimize setup. Obtain approval before any R upgrade or package installation. Record package versions and sessionInfo(), data sources and release, all preprocessing and filtering, executable instructions, and input and output locations. The local Git 2.39.5 repository is initialized for setup. Keep it local until publication is authorized.

## Course documents consulted

- `BIOM5350_2026_Final_Project_Specifications.docx`
- `BIOM5350_Final_Project_Disclosure.docx`
