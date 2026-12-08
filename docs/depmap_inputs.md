# DepMap Public 26Q3 input provenance

The student selected and manually downloaded both 26Q3 files and confirmed the release on November 30, 2026. The files were readable in `data/raw/DepMap_Public_26Q3/` and were opened read-only. The student retained the complete pan-cancer inputs.

Use the [official DepMap data page](https://depmap.org/portal/data_page/), select **DepMap Public 26Q3**, and choose the exact filenames below. The [official 26Q3 announcement](https://forum.depmap.org/t/announcing-the-26q3-release/4692) documents the release. The source object URLs were verified from the two original files' browser download metadata. The browser received expiring signed URLs. The links below record the release-specific object locations with their temporary authorization parameters removed. For a fresh signed link, use the portal.

| Exact filename | Bytes | Release-specific source object | Local MD5 |
| --- | ---: | --- | --- |
| `CRISPRGeneEffect.csv` | 497139964 | [Chronos gene effects](https://storage.googleapis.com/depmap-external-downloads-3/downloads-by-canonical-id/26q3-public-13a1.3/CRISPRGeneEffect.csv) | `a0a87b48137996f620437604b8c2eb79` |
| `Model.csv` | 789805 | [Model annotations](https://storage.googleapis.com/depmap-external-downloads-3/downloads-by-canonical-id/public-26q3-526b.20/Model.csv) | `a7423dbf345fcf5a822ab5fc7e854e5c` |

Local SHA-256 digests:

- `CRISPRGeneEffect.csv` — `1e0c492944a7297c0eda179081a1e81a1cfe41a97628facd7eddbdda1a7504ee`
- `Model.csv` — `65eb1895800e71a963a3ab56e5d08c8d006cb0d9e7aa68f7e34a3810a2a3cbc7`

These are locally computed fingerprints. Publisher checksums were not available for comparison. The QC script regenerates bytes, MD5, dimensions, and R session details. The two input files are sufficient for model-level QC.
