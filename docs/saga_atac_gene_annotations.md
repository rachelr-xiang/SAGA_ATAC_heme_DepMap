# Draft human SAGA and ATAC gene annotations

**Approved by the student on November 30, 2026.** This gene-level roster includes alternative paralogs and reported associates. A purified complex can contain only one of several alternatives, so counting all annotated genes gives a different total from counting subunits in one complex. “—” in a membership column means outside the canonical roster supported by the cited sources. “Unreviewed” in the other-complex column indicates an open evidence check. The table retains the proposed co-dependency roles and their evidence flags. The initial QC verified unique DepMap 26Q3 mappings for all entries.

| Gene | SAGA | ATAC | Functional module | Other complexes or contexts | Relevant alternative or alias | Proposed role | Sources |
| --- | --- | --- | --- | --- | --- | --- | --- |
| KAT2A | Yes | Yes | HAT catalytic | Unreviewed | GCN5; alternative KAT2B | Shared | A, C, D, E |
| KAT2B | Alternative | Alternative | HAT catalytic | Unreviewed | PCAF; alternative KAT2A | Shared alternative, assess separately | C, D, E |
| SGF29 | Yes | Yes | HAT module, histone reader | Unreviewed | CCDC101, STAF36 | Shared | A, C, D, E |
| TADA3 | Yes | Yes | HAT adaptor | Unreviewed | ADA3 | Shared | A, C, D, E |
| TADA2B | Yes | — | HAT adaptor | Unreviewed | ADA2B; paralog TADA2A | SAGA candidate | A, C, E |
| TADA2A | — | Yes | HAT adaptor | Unreviewed | ADA2A; paralog TADA2B | ATAC candidate | C, D, E |
| TADA1 | Yes | — | Structural core | Unreviewed | ADA1 | SAGA candidate | A, B |
| SUPT3H | Yes | — | Structural core | Unreviewed | SPT3 | SAGA candidate | A, B |
| SUPT7L | Yes | — | Structural core | Unreviewed | SPT7L | SAGA candidate | A, B |
| SUPT20H | Yes | — | Structural core | Unreviewed | SPT20 | SAGA candidate | A, B |
| TAF5L | Yes | — | Structural core | Unreviewed | TFIID paralog TAF5 | SAGA candidate | A, B, H |
| TAF6L | Yes | — | Structural core | Unreviewed | TFIID paralog TAF6 | SAGA candidate | A, B, H |
| TAF9 | Alternative | — | Structural core | TFIID | TAF9B | Hold from conservative set | E, H |
| TAF9B | Yes, alternative to TAF9 | — | Structural core | TFIID reported in isoform literature | TAF9 | Hold from conservative set | A, B, E, I |
| TAF10 | Yes | — | Structural core | TFIID | — | Hold from conservative set | A, B, H |
| TAF12 | Yes | — | Structural core | TFIID | — | Hold from conservative set | A, B, H |
| TRRAP | Yes | — | Activator binding | TIP60/EP400 | — | Hold from conservative set | A, B, J |
| ATXN7 | Yes | — | DUB module anchor | Unreviewed | SCA7; ATXN7L1, ATXN7L2 | SAGA candidate, review alternative anchors | A, B, E |
| ATXN7L1 | Reported alternative | — | Candidate DUB anchor | Context-dependent | ATXN7, ATXN7L2 | Hold pending evidence review | E |
| ATXN7L2 | Reported alternative | — | Candidate DUB anchor | Context-dependent | ATXN7, ATXN7L1 | Hold pending evidence review | E |
| USP22 | Yes | — | DUB catalytic | Unreviewed | USP27X and USP51 are alternative DUB enzymes outside SAGA in cited study | SAGA candidate | A, E, F |
| ATXN7L3 | Yes | — | DUB adaptor | USP27X and USP51 DUB assemblies | — | Hold from conservative set | A, E, F |
| ENY2 | Yes | — | DUB adaptor | TREX-2 and USP27X/USP51 DUB assemblies | — | Hold from conservative set | A, E, F, G |
| SF3B3 | Yes | — | Splicing-associated module | SF3b spliceosomal complex | — | Hold from conservative set | A, B |
| SF3B5 | Yes | — | Splicing-associated module | SF3b spliceosomal complex | — | Hold from conservative set | A, B |
| YEATS2 | — | Yes | Scaffold and histone reader | Unreviewed | Forms histone-fold pair with DR1 | ATAC candidate | C, D, E |
| ZZZ3 | — | Yes | Scaffold and histone recognition | Unreviewed | ATAC1 | ATAC candidate | C, D, E |
| CSRP2BP | — | Yes | Non-HAT-module subunit with acetyltransferase activity | Unreviewed | ATAC2, KAT14 | ATAC candidate | C, D, E |
| MBIP | — | Yes | Non-HAT-module subunit | MAPK regulator also reported | — | ATAC candidate, review signaling role | C, D, E |
| DR1 | — | Yes | Histone-fold subunit | NC2 with DRAP1 | NC2β; DRAP1 is its NC2 partner | Hold from conservative set | C, D, E |
| WDR5 | — | Yes | WD40 scaffold | SET1/MLL complexes | — | Hold from conservative set | C, D, E |
| HCFC1 | Reported associate | Reported associate | Unassigned | Context-dependent copurification | HCF1 | Hold pending evidence review | C, D |
| UBAP2L | — | Reported associate | Unassigned | Context-dependent copurification | — | Hold pending evidence review | C, D |
| MAP3K7 | — | Reported associate | Unassigned | MAPK signaling | TAK1 | Hold pending evidence review | C, D |
| POLE3 | — | Reported associate | Unassigned | DNA polymerase ε and CHRAC | CHRAC17 | Hold pending evidence review | C, D |
| POLE4 | — | Reported associate | Unassigned | DNA polymerase ε | — | Hold pending evidence review | C, D |
| TBP | Interactor | Interactor or isolate-dependent associate | Transcription initiation | TFIID and other initiation assemblies | TATA-binding protein | Hold pending evidence review | A, C, D, H |

Proposed conservative partners are marked “SAGA candidate” or “ATAC candidate.” The table flags anchor paralogs and MBIP for contextual interpretation. Other documented complex memberships provide context for interpreting gene knockouts. The roster is broader than the conservative comparison sets.

## Evidence

- **A** [Structure of the human SAGA coactivator complex](https://www.nature.com/articles/s41594-021-00682-7). Endogenous human SAGA structure and composition.
- **B** [Cryo-EM structure of human SAGA transcriptional coactivator complex](https://www.nature.com/articles/s41421-022-00489-w). Independent endogenous human SAGA structure, including the SF3B module.
- **C** [Human ATAC is a GCN5/PCAF-containing acetylase complex with a novel NC2-like histone fold module that interacts with the TATA-binding protein](https://pmc.ncbi.nlm.nih.gov/articles/pmid/18838386/). Human affinity purification, mass spectrometry, and biochemical characterization.
- **D** [The metazoan ATAC and SAGA coactivator HAT complexes regulate different sets of inducible target genes](https://pmc.ncbi.nlm.nih.gov/articles/PMC11115597/). Human TADA2A purification and comparison with other ATAC isolates in Table 1.
- **E** [ATAC and SAGA co-activator complexes utilize co-translational assembly, but their cellular localization properties and functions are distinct](https://pmc.ncbi.nlm.nih.gov/articles/PMC10591836/). Human assembly experiments and literature-based composition in Figure 1. ATXN7L1/2 alternative-anchor status is recorded as reported and needs review of the underlying incorporation evidence.
- **F** [ATXN7L3 and ENY2 coordinate activity of multiple H2B deubiquitinases important for cellular proliferation and tumor growth](https://pmc.ncbi.nlm.nih.gov/articles/PMC4874879/). Human evidence for alternative DUB complexes.
- **G** [Transcription and mRNA export machineries SAGA and TREX-2 maintain monoubiquitinated H2B balance required for DNA repair](https://pmc.ncbi.nlm.nih.gov/articles/PMC6168256/). Human evidence concerning ENY2 and TREX-2.
- **H** [Chaperonin CCT checkpoint function in basal transcription factor TFIID assembly](https://pmc.ncbi.nlm.nih.gov/articles/PMC6292499/). Human TFIID proteomics and TAF allocation.
- **I** [Epigenetics and transcription regulation during eukaryotic diversification: the saga of TFIID](https://pmc.ncbi.nlm.nih.gov/articles/PMC6672047/). Supporting perspective with comparative TAF paralog analysis. TAF9B usage may depend on cell context.
- **J** [Structure of the human TIP60 complex](https://www.nature.com/articles/s41467-024-51259-z). Direct structural evidence for TRRAP in human TIP60/EP400.
