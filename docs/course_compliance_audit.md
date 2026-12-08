# BIOM 5350 repository and submission audit

Audited against the original 2026 BIOM/CIS/MTR 5350 final project specifications on November 30, 2026.

| Requirement | Evidence and status |
| --- | --- |
| End-to-end reproducible and human-readable code | Numbered, commented R scripts and the master launcher reproduce the results from the two public release files and curated project inputs. A fresh-directory run is documented in [reproducibility verification](reproducibility_verification.md). |
| README | The [README](../README.md) explains the question, cohort, data access, prerequisites, execution steps, outputs, and limitations. It embeds the main display and links the grading tables. |
| Reproducible display item | The final PDF and PNG are included. The master recreates them and all supporting figures and tables. |
| Analytical implementation plan and AI history | The [analysis plan](../analysis_plan.md) and [AI prompt and response history](../ai_history/prompt_history.md) are included. Both documents are required when AI is used. |
| Human methodological decisions | The [decision log](../decision_log.md) documents the student's approvals and rationale for release selection, gene sets, cohort, formal testing, broad-dependency cutoffs, and exploratory correlations. |
| Public cloneable repository | Pending the student's approval to publish. The local repository has no remote. |
| Short write-up | Completed according to the student. The write-up itself was outside the scope of this repository audit. The course calls for a write-up of at most three pages including the display item, minimum 11-point text and 0.75-inch margins, and references outside the page limit. It should explain the rationale, dataset and methods, results, and the student's interpretation. |

## AI history coverage

The saved history was checked against the available project chat and the original pasted requests. It contains the initial planning and project setup, release confirmation and approved gene annotations, cohort decisions, descriptive analysis, statistical and threshold decisions, Figure 3b revision, exploratory co-dependency, final figure preparation, and submission refinements. No missing substantive prompt or final response was identified in the available chat. Tool traces and attachment wrappers are omitted. Local account paths are redacted. Exchanges outside this chat were unavailable for audit, and none were reconstructed.

The course also expects the student to understand the code and explain the rationale and interpretation. The recorded decisions document student input. The specifications allow an optional appendix outside the page limit for evidence of how the student developed their understanding.

## Guided review status

On December 7, 2026, the student reported completing a guided conceptual review of five core scripts in a separate ChatGPT conversation. The [decision log](../decision_log.md#december-7-2026--student-reported-guided-code-review) records the scope and follow-up topics from the student's account. The separate transcript and the student's individual answers were unavailable for this audit.


The student also reported independently completing the full pipeline in macOS Terminal on December 7, 2026. This execution complements the guided review and used the existing project directory. See the [verification record](reproducibility_verification.md#december-7-student-reported-independent-rerun) for the distinction from the clean-directory tests. Code development was AI-assisted.
