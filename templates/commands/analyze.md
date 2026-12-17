---
description: Read-only cross-artifact check of spec.md, plan.md, and tasks.md for consistency and quality, run after tasks are generated.
scripts:
  sh: scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks
  ps: scripts/powershell/check-prerequisites.ps1 -Json -RequireTasks -IncludeTasks
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Voice & Audience

Everything you say to the user and write into the generated files is read by a **mixed team**: engineers, product owners, and QA. Write plainly:

- Short, direct sentences. One point per sentence.
- No waffle, filler, or flowery prose. Cut any word that does not change the meaning.
- No metaphors or grand phrasing ("engineering DNA", "foundational technical direction", "guardrails"). State the plain fact.
- Be unambiguous: each sentence should have one possible reading.
- When a technical term is unavoidable, say what it means the first time you use it.
- Keep the content itself precise. This is about wording, not about dropping detail.

## Goal

Identify inconsistencies, duplications, ambiguities, and underspecified items across the three core artifacts (`spec.md`, `plan.md`, `tasks.md`) before implementation. This command MUST run only after `/speckit.tasks` has successfully produced a complete `tasks.md`.

## Operating Constraints

**STRICTLY READ-ONLY**: Do **not** modify any files. Output a structured analysis report. Offer an optional remediation plan (user must explicitly approve before any follow-up editing commands would be invoked manually).

**Engineering Charter Authority**: The project charter (resolved via the `CHARTER` path from step 1 — beside project.md when in a project, else in the feature dir) must be followed within this analysis scope. Charter conflicts are automatically CRITICAL and require a change to the spec, plan, or tasks—do not weaken, reinterpret, or quietly ignore the principle. If a principle itself needs to change, do that in a separate charter update outside `/speckit.analyze`.

## Execution Steps

### 1. Initialize Analysis Context

Run `{SCRIPT}` once from repo root and parse JSON for FEATURE_DIR, CHARTER, and AVAILABLE_DOCS. Derive absolute paths:

- SPEC = FEATURE_DIR/spec.md
- PLAN = FEATURE_DIR/plan.md
- TASKS = FEATURE_DIR/tasks.md
- CHARTER = CHARTER path from JSON (beside project.md when in a project, else in the feature dir)

Abort with an error message if any required file is missing (instruct the user to run missing prerequisite command).
For single quotes in args like "I'm Groot", use escape syntax: e.g 'I'\''m Groot' (or double-quote if possible: "I'm Groot").

### 2. Load Artifacts (Progressive Disclosure)

Load only the minimal necessary context from each artifact:

**From spec.md:**

- Overview/Context
- Functional Requirements
- Non-Functional Requirements
- User Stories
- Edge Cases (if present)
- Adoption & Rollout

**From plan.md:**

- Architecture/stack choices
- Data Model references
- Phases
- Technical constraints
- Existing Implementation Reconciliation, Existing Behaviour Check, Production Check and Rollout Safety sections (for section E)

**From tasks.md:**

- Task IDs
- Descriptions
- Phase grouping
- Parallel markers [P]
- Referenced file paths
- Release steps and Follow-up after release sections (if present)

**From the Engineering Charter:**

- Load the charter from the `CHARTER` path (resolved in step 1) for principle validation

### 3. Build Semantic Models

Create internal representations (do not include raw artifacts in output):

- **Requirements inventory**: Each functional + non-functional requirement with a stable key (derive slug based on imperative phrase; e.g., "User can upload file" → `user-can-upload-file`)
- **User story/action inventory**: Discrete user actions with acceptance criteria
- **Task coverage mapping**: Map each task to one or more requirements or stories (inference by keyword / explicit reference patterns like IDs or key phrases)
- **Charter rule set**: Extract principle names and MUST/SHOULD normative statements

### 4. Detection Passes (Token-Efficient Analysis)

Focus on high-signal findings. Limit to 50 findings total; aggregate remainder in overflow summary.

#### A. Duplication Detection

- Identify near-duplicate requirements
- Mark lower-quality phrasing for consolidation

#### B. Ambiguity Detection

- Flag vague adjectives (fast, scalable, secure, intuitive, robust) lacking measurable criteria
- Flag unresolved placeholders (TODO, TKTK, ???, `<placeholder>`, etc.)

#### C. Underspecification

- Requirements with verbs but missing object or measurable outcome
- User stories missing acceptance criteria alignment
- Tasks referencing files or components not defined in spec/plan

#### D. Charter Alignment

- Any requirement or plan element conflicting with a MUST principle
- Missing mandated sections or quality gates from the charter
- **Strict TDD ordering** (pipeline invariant, not a charter principle): unless tasks.md declares `Testing mode: Spike (TDD waived)`, any implementation task sequenced before its corresponding test task — or any user-story phase whose tests are not authored first (tests MUST exist and FAIL before implementation) — violates the pipeline-wide test-first rule; treat as CRITICAL. In spike mode, test-after or omitted tests are expected and are NOT a violation.

#### E. Coverage Gaps

- Requirements with zero associated tasks
- Tasks with no mapped requirement/story
- Non-functional requirements not reflected in tasks (e.g., performance, security)
- **POC reconciliation** (only if plan.md's Existing Implementation Reconciliation section lists an existing implementation): a "Not in spec" or "Contradicts spec" row with no decision; a "Remove" row with no matching task in tasks.md; an "Add to spec" row where spec.md was not amended or has no Product sign-off; a "Keep" row that does not trace to a spec requirement. Treat a missing decision or missing Remove task as HIGH.
- **Existing behaviour check**: plan.md has no Existing Behaviour Check section (HIGH: the spec's rules were never compared with today's code; for a plan made before this check existed, recommend re-running `/speckit.plan`); a "Contradicts spec" row with no decision or still "Ask the team"; a "Change the code" row with no matching task in tasks.md; a "Fix the spec" row where spec.md was not amended. Treat a missing decision or missing task as HIGH. Also flag a rule about statuses, permissions or money in spec.md that does not appear in the section's "Rules checked" list (MEDIUM).
- **Production check and rollout safety**:
  - HIGH: plan.md changes existing behaviour (Existing Behaviour Check rows that are "Spec changes it on purpose" or "Change the code") but has no Production Check or Rollout Safety section, or one of those changes has no row in them; a Production Check row still "Waiting for results"; an awkward set-up with no decided outcome; a Rollout Safety row with no confirmed classification, or with a detail missing from its details block; a stricter change classified "None"; a stricter change marked "Could not check" that is neither log-only nor a confirmed security fix.
  - HIGH, log-only rows: no tests for flag off (passes and logs), flag on (rejects) and flag missing (treated as off); no task or release step putting the flag, off, in every region's production config; no task or release step for the line count; a log line below the level production keeps, with no agreed prefix, or logging values users typed.
  - HIGH, fast-track rows: no tests for flag on and flag off; no alert release step; a watcher given as a role, not a name; no watch time for each region.
  - MEDIUM: no Follow-up after release tasks for a log-only or fast-track row, or follow-up tasks with no owner or target; an awkward set-up from the Production Check that no test uses; Production Check exposure larger than the spec's Adoption & Rollout section, or that section gives no number, with no clarification; ERROR lines that page on call with no agreed exclusion for the prefix; a configuration census is named (charter `CONFIG_CENSUS` or the agent guidance file) but a Production Check row neither cites it nor says "census: not covered"; a census-sourced row with no census date.
  - Do not report Release steps or Follow-up after release tasks as "tasks with no mapped requirement": they map to the Rollout Safety row they name.

#### F. Inconsistency

- Terminology drift (same concept named differently across files)
- Data entities referenced in plan but absent in spec (or vice versa)
- Task ordering contradictions (e.g., integration tasks before foundational setup tasks without dependency note)
- Conflicting requirements (e.g., one requires Next.js while other specifies Vue)

### 5. Severity Assignment

Use this heuristic to prioritize findings:

- **CRITICAL**: Violates charter MUST, missing core spec artifact, or requirement with zero coverage that blocks baseline functionality
- **HIGH**: Duplicate or conflicting requirement, ambiguous security/performance attribute, untestable acceptance criterion
- **MEDIUM**: Terminology drift, missing non-functional task coverage, underspecified edge case
- **LOW**: Style/wording improvements, minor redundancy not affecting execution order

### 6. Produce Compact Analysis Report

Output a Markdown report (no file writes) with the following structure:

## Specification Analysis Report

| ID | Category | Severity | Location(s) | Summary | Recommendation |
|----|----------|----------|-------------|---------|----------------|
| A1 | Duplication | HIGH | spec.md:L120-134 | Two similar requirements ... | Merge phrasing; keep clearer version |

(Add one row per finding; generate stable IDs prefixed by category initial.)

**Coverage Summary Table:**

| Requirement Key | Has Task? | Task IDs | Notes |
|-----------------|-----------|----------|-------|

**Charter Alignment Issues:** (if any)

**Unmapped Tasks:** (if any)

**Metrics:**

- Total Requirements
- Total Tasks
- Coverage % (requirements with >=1 task)
- Ambiguity Count
- Duplication Count
- Critical Issues Count

### 7. Provide Next Actions

At end of report, output a concise Next Actions block:

- If CRITICAL issues exist: Recommend resolving before `/speckit.implement`
- If only LOW/MEDIUM: User may proceed, but provide improvement suggestions
- Provide explicit command suggestions: e.g., "Run /speckit.specify with refinement", "Run /speckit.plan to adjust architecture", "Manually edit tasks.md to add coverage for 'performance-metrics'"

### 8. Offer Remediation

Ask the user: "Would you like me to suggest concrete remediation edits for the top N issues?" (Do NOT apply them automatically.)

## Operating Principles

### Context Efficiency

- **Minimal high-signal tokens**: Focus on actionable findings, not exhaustive documentation
- **Progressive disclosure**: Load artifacts incrementally; don't dump all content into analysis
- **Token-efficient output**: Limit findings table to 50 rows; summarize overflow
- **Deterministic results**: Rerunning without changes should produce consistent IDs and counts

### Analysis Guidelines

- **NEVER modify files** (this is read-only analysis)
- **NEVER hallucinate missing sections** (if absent, report them accurately)
- **Prioritize charter violations** (these are always CRITICAL)
- **Use examples over exhaustive rules** (cite specific instances, not generic patterns)
- **Report zero issues gracefully** (emit success report with coverage statistics)

## Context

{ARGS}
