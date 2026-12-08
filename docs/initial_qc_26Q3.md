# DepMap 26Q3 initial QC

Run from the project root with the existing R 4.1.2 and data.table 1.14.2.

```sh
Rscript --vanilla R/01_inspect_depmap.R 26Q3
```

Reports are generated in `tables/qc/26Q3/`. The primary reports are `dataset_qc_summary.csv`, `modelid_matching_summary.csv`, `hematologic_disease_counts.csv`, `proposed_cohort_inclusion.csv`, and `gene_mapping_verification.csv`. The two unmatched-ID reports distinguish screen-only rows from annotation-only rows. The manifest and column inventories preserve dimensions, file sizes, checksums, schema, and field-level missingness.

## Observations

- All 1,361 screened ModelIDs matched annotations, covering 53.29% of the 2,554 annotated ModelIDs. There were 1,193 annotation-only IDs, zero screen-only IDs, and zero duplicate or invalid IDs on either side.
- The matrix has 18,434 numeric gene columns and a blank identifier header read as V1. All gene headers parsed uniquely by symbol and Entrez ID. There were 814,645 missing scores (3.25%) across 1,352 genes. Model metadata had 56,938 missing values (46.45%) across 39 fields, including 26 missing lineage annotations and one missing primary disease in the full metadata. ModelID, subtype, and ModelType had no missing values.
- The 1,361 screened models consist of 1,253 cell lines and 108 organoids. All 127 provisionally assigned hematologic malignancy models and all 11 ambiguous hematologic models are confirmed cell lines. Four non-cancerous cell lines and three solid tumor models were retained in the audit. The solid tumor records qualified only by collection site and include one organoid.
- All 37 approved roster entries map uniquely. Thirty-six map by exact symbol. CSRP2BP maps to KAT14 via verified NCBI Gene ID 57325. The approved roster itself is preserved. [NCBI Gene KAT14](https://www.ncbi.nlm.nih.gov/gene/57325/)
- AML totals 32 under the original DepMap AML primary disease label, including 23 with exact AML subtype, four AML NOS, two acute monoblastic/monocytic leukemia, and one each with AML with myelodysplasia-related changes, acute promyelocytic leukemia, and myeloid leukemia associated with Down syndrome. Approve which of these subtypes belong in the final AML cohort. DLBCL includes 16 DLBCL NOS lines. The activated B-cell and germinal center B-cell labels, two each, remain unassigned alongside six broad NHL labels and one acute leukemia of ambiguous lineage. ALK-positive and ALK-negative ALCL are proposed separately.

## QC script changes and rationale

- Read the existing release folder without moving or rewriting the CSVs. Recognize the unnamed score ID header and audit ModelID format and match direction.
- Added reproducible dataset and matching summaries, file sizes, and approved gene mapping from headers. Used a single documented Entrez alias for CSRP2BP.
- Added release-observed exact labels for CML and DLBCL NOS and other specific malignancies. Preserved original annotation combinations, surfaced unassigned groups and collection-site-only flags, and computed proposed support from unique confirmed screened cell lines. At that QC stage, cohort-level threshold eligibility was provisional. The subsequently approved cohort is recorded in the analysis plan. No disease-level dependency score summaries were generated.
