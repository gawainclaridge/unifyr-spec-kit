# Changelog

<!-- markdownlint-disable MD024 -->

All notable changes to the Specify CLI and templates are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Re-running `/speckit.plan` now **updates** the existing plan.md instead of replacing it with the blank template. `setup-plan.sh` / `setup-plan.ps1` keep an existing plan and report `PLAN_MODE` (`new`, `update` or `fresh`) and `PLAN_BACKUP` in their output. In update mode the plan keeps every recorded decision and answer, redoes only open rows (undecided, "Ask the team", "Waiting for results"), re-checks what a changed spec affects, and adds sections an older plan is missing. `/speckit.plan --fresh` (`-Fresh` for the PowerShell script) starts again from the template after backing the old plan up to `plan.md.<timestamp>.bak`. Before this, any re-run (for example to re-decide an "Ask the team" row, as `/speckit.tasks` told users to do) silently wiped every answer in the plan. `/speckit.tasks` and `/speckit.implement` now say a row can be decided by re-running `/speckit.plan` or by editing plan.md.

### Added

- `/speckit.plan` now runs a **Production Check** (step 4d) and **Rollout Safety** (step 4e) for every change to existing behaviour. The Production Check drafts read-only queries (counts and customer ids, per region) for configuration, data states and usage, and records the results; awkward set-ups found become test scenarios. Rollout Safety classifies each change: a change that makes something stricter ships **log-only first** behind a flag that is off on release; a security fix takes the **fast track** (ships enforcing with a log line, an alert in every region and a named watcher). The plan template has new Production Check and Rollout Safety sections. A production set-up the spec gives no outcome for, or a working flow that will break for exposed customers, goes back to `/speckit.clarify`. Log-only and fast-track lines use separate prefixes (`LOG_ONLY_REJECT` / `ENFORCED_REJECT` by default); alert thresholds stay with the regression process. `/speckit.tasks` generates the flag, log line and both-flag-state tests plus **Release steps** (work a person does outside the code) and **Follow-up after release** sections, and stops on results still pending; `/speckit.implement` refuses to add an unplanned stricter check; `/speckit.taskstoissues` raises the follow-up as its own ticket with a due date; `/speckit.analyze` flags missing or incomplete rows. `/speckit.charter` records the team-wide settings as named fields (`PROD_READ_ROUTE`, `LOG_ONLY_PREFIX`, `ENFORCED_PREFIX`, `LOG_COUNT_METHOD`, `LOG_ONLY_DURATION`, `FLAG_TURN_ON_OWNER`, `FAST_TRACK_TIMING`); the plan asks per feature for any left as `TODO`. `/speckit.analyze` now loads the plan sections its coverage checks need. Existing tests listed on "Spec changes it on purpose" rows now get update tasks too. Source: the Engineering draft "Changing existing behaviour: look at production, then log-only" (Confluence page 5592907812), written after the November 2026 lead registration incident.
- `/speckit.plan` now reconciles any POC or existing code against the spec (step 4b). It reads the spec's new "Existing Implementation / Prior Art" section, or asks the engineer if there is a POC (it does not guess). It inventories what the code does, flags anything not in the spec or contradicting it, and asks the engineer for a Remove / Defer / Add-to-spec decision on each item, one at a time. Before this, the plan only checked that it did not exceed the spec, so POC extras outside the MLP were never questioned. The plan template has a new Existing Implementation Reconciliation section, and `/speckit.tasks` turns "Remove" rows into tasks and stops if any row is undecided, and `/speckit.analyze` flags undecided rows, Remove rows with no task, and Add-to-spec rows with no spec amendment.
- `/speckit.plan` always runs a new **Existing Behaviour Check** (step 4c). It lists the spec's rules about things that already exist in the product (statuses, permissions, roles, money, visibility), searches the code and existing tests for today's behaviour, and asks the engineer to decide each conflict the spec does not intend: Change the code, Fix the spec (Product signs off) or Ask the team (back to `/speckit.clarify`). Before this, only a POC built for the feature was compared with the spec, so conflicts with older product code (e.g. an admin endpoint that can undo a status the spec calls permanent) surfaced only during `/speckit.implement`. The plan template has a new Existing Behaviour Check section, `/speckit.tasks` turns "Change the code" rows into test-first tasks and stops on undecided rows, `/speckit.analyze` flags missing or undecided rows, and `/speckit.implement` follows the recorded decisions instead of asking again.

### Fixed

- `/speckit.clarify` can be run repeatedly again. Once a spec had a Clarifications section (especially one ending `Still to clarify: none`), a repeat run could answer "No critical ambiguities" and send the team on to charter or plan unless they forced it. A repeat run is now treated as a deliberate request for another look: it re-checks follow-ups to earlier answers, low-impact leftovers, vague answers and untestable requirements, and asks at least one question. `/speckit.clarify <topic>` aims the run at that topic. The "no ambiguities" exit applies to first runs only.

### Changed

- `/speckit.taskstoissues`: spec links no longer 404 on Bitbucket Cloud when the branch name contains `/` (e.g. `feature/...`, `spec/WOW-5088-1`). Bitbucket Cloud cannot open a file by such a branch name, so each reference is now a pair: a **pinned link** to the pushed commit (`src/<commit>/<path>?at=<branch>`), labelled with the spec version, and a **latest link** to the branch page (`/branch/<branch>`, then View source). Section anchors now use the heading (`#markdown-header-...` on Bitbucket Cloud) instead of line numbers, which did nothing on formatted .md pages. Individual tasks no longer carry their own link; one `Tasks:` line links to the story's phase in tasks.md.
- `/speckit.taskstoissues --sync`: moves pinned links to the newest pushed commit on every run, even when the spec version has not changed, and now also refreshes the Epic's spec and plan links. Links in comments are never updated, so spec links belong in the description.
- `/speckit.clarify` now says plainly when to run it again. Its coverage table separates **Not reached** (important, but over this run's question limit) from **Outstanding** (low impact) and **Deferred to plan**. If anything is Not reached, it tells the team to run clarify again and no longer offers `/speckit.plan` as an equal choice. Each run records a `Still to clarify:` line in the spec's Clarifications session.
- `/speckit.plan` warns (but does not stop) when the spec's latest `Still to clarify:` line lists topics, when clarify was never run, or when it cannot tell. The result is recorded as **Clarify Status** in plan.md and repeated in the final report.
- Jira keys keep their uppercase in branch and folder names. `/speckit.specify` with a short name like `RED-6543 multi currency` now creates `004-RED-6543-multi-currency`, which Jira links to the issue (a lowercase key is not linked). Only keys typed in uppercase are affected. `/speckit.specify` also asks the agent to start the short name with the feature's Epic key.

## [1.1.13] - 2026-09-28

### Added

- Specs can live in a separate specs-only repository. New features and projects are created in `SPECIFY_SPECS_DIR` when set, otherwise in a sibling `unifyr-specs` clone when present, otherwise in `specs/` of the current repo (unchanged behaviour). Feature branches are created in the repository that holds the specs, and when that is a separate repo its branch identifies the current feature.
- Existing features are looked up in both the specs directory and the current repo's `specs/`, so work started in a code repo keeps resolving after a shared spec repo is cloned.
- A feature whose directory exists is accepted by the prerequisite check even when its name has no `NNN-` prefix (e.g. `SPECIFY_FEATURE=RED-6543-multi-currency`).
- `check-prerequisites` and `create-new-feature` report `SPECS_REPO_ROOT`; `/speckit.taskstoissues` builds spec deep links from that repo's remote.

## [1.1.12] - 2026-09-24

### Changed

- `/speckit.clarify`: the options table now comes before the recommendation, so the team sees every option before the suggested answer.

## [1.1.11] - 2026-09-24

### Changed

- `/speckit.taskstoissues`: tickets are written for QA and Product and built from the whole spec (What this is / Why now / How to test / Risk, plus customer, admin, release and Support notes when the spec has them). How to test is the ticket's acceptance criteria: the spec's acceptance scenarios rewritten as QA steps, each tagged with the scenario it checks, with every scenario covered. The spec's scenarios are no longer copied onto the ticket.
- `/speckit.taskstoissues`: checks the Jira project first: proposes an issue type such as Tech Debt for internal work (asks first), finds the right story points field, uses the Engineering Notes and Feature Flag fields when present. Task checklists show done and dropped tasks.
- `/speckit.taskstoissues --sync`: refreshes only the task checklist, spec link and version pin. When the spec has changed, it lists the test steps that cite a changed scenario and asks before changing them.
- `/speckit.clarify`: every question must include a plain-language `**Question**:` line before the recommendation.
- `/speckit.specify` and `/speckit.clarify`: acceptance scenarios must be checkable by QA in the product; build checks belong in plan.md or tasks.md.

### Fixed

- `specify init --here --force` no longer overwrites existing files in `.specify/memory/` (such as `charter.md`) when upgrading a project.

## [0.0.22] - 2025-11-07

- Support for VS Code/Copilot agents, and moving away from prompts to proper agents with hand-offs.
- Move to use `AGENTS.md` for Copilot workloads, since it's already supported out-of-the-box.
- Adds support for the version command. ([#486](https://github.com/github/spec-kit/issues/486))
- Fixes potential bug with the `create-new-feature.ps1` script that ignores existing feature branches when determining next feature number ([#975](https://github.com/github/spec-kit/issues/975))
- Add graceful fallback and logging for GitHub API rate-limiting during template fetch ([#970](https://github.com/github/spec-kit/issues/970))

## [0.0.21] - 2025-10-21

- Fixes [#975](https://github.com/github/spec-kit/issues/975) (thank you [@fgalarraga](https://github.com/fgalarraga)).
- Adds support for Amp CLI.
- Adds support for VS Code hand-offs and moves prompts to be full-fledged chat modes.
- Adds support for `version` command (addresses [#811](https://github.com/github/spec-kit/issues/811) and [#486](https://github.com/github/spec-kit/issues/486), thank you [@mcasalaina](https://github.com/mcasalaina) and [@dentity007](https://github.com/dentity007)).
- Adds support for rendering the rate limit errors from the CLI when encountered ([#970](https://github.com/github/spec-kit/issues/970), thank you [@psmman](https://github.com/psmman)).

## [0.0.20] - 2025-10-14

### Added

- **Intelligent Branch Naming**: `create-new-feature` scripts now support `--short-name` parameter for custom branch names
  - When `--short-name` provided: Uses the custom name directly (cleaned and formatted)
  - When omitted: Automatically generates meaningful names using stop word filtering and length-based filtering
  - Filters out common stop words (I, want, to, the, for, etc.)
  - Removes words shorter than 3 characters (unless they're uppercase acronyms)
  - Takes 3-4 most meaningful words from the description
  - **Enforces GitHub's 244-byte branch name limit** with automatic truncation and warnings
  - Examples:
    - "I want to create user authentication" → `001-create-user-authentication`
    - "Implement OAuth2 integration for API" → `001-implement-oauth2-integration-api`
    - "Fix payment processing bug" → `001-fix-payment-processing`
    - Very long descriptions are automatically truncated at word boundaries to stay within limits
  - Designed for AI agents to provide semantic short names while maintaining standalone usability

### Changed

- Enhanced help documentation for `create-new-feature.sh` and `create-new-feature.ps1` scripts with examples
- Branch names now validated against GitHub's 244-byte limit with automatic truncation if needed

## [0.0.19] - 2025-10-10

### Added

- Support for CodeBuddy (thank you to [@lispking](https://github.com/lispking) for the contribution).
- You can now see Git-sourced errors in the Specify CLI.

### Changed

- Fixed the path to the charter in `plan.md` (thank you to [@lyzno1](https://github.com/lyzno1) for spotting).
- Fixed backslash escapes in generated TOML files for Gemini (thank you to [@hsin19](https://github.com/hsin19) for the contribution).
- Implementation command now ensures that the correct ignore files are added (thank you to [@sigent-amazon](https://github.com/sigent-amazon) for the contribution).

## [0.0.18] - 2025-10-06

### Added

- Support for using `.` as a shorthand for current directory in `specify init .` command, equivalent to `--here` flag but more intuitive for users.
- Use the `/speckit.` command prefix to easily discover Spec Kit-related commands.
- Refactor the prompts and templates to simplify their capabilities and how they are tracked. No more polluting things with tests when they are not needed.
- Ensure that tasks are created per user story (simplifies testing and validation).
- Add support for Visual Studio Code prompt shortcuts and automatic script execution.

### Changed

- All command files now prefixed with `speckit.` (e.g., `speckit.specify.md`, `speckit.plan.md`) for better discoverability and differentiation in IDE/CLI command palettes and file explorers

## [0.0.17] - 2025-09-22

### Added

- New `/clarify` command template to surface up to 5 targeted clarification questions for an existing spec and persist answers into a Clarifications section in the spec.
- New `/analyze` command template providing a non-destructive cross-artifact discrepancy and alignment report (spec, clarifications, plan, tasks, charter) inserted after `/tasks` and before `/implement`.
  - Note: Charter rules are explicitly treated as non-negotiable; any conflict is a CRITICAL finding requiring artifact remediation, not weakening of principles.

## [0.0.16] - 2025-09-22

### Added

- `--force` flag for `init` command to bypass confirmation when using `--here` in a non-empty directory and proceed with merging/overwriting files.

## [0.0.15] - 2025-09-21

### Added

- Support for Roo Code.

## [0.0.14] - 2025-09-21

### Changed

- Error messages are now shown consistently.

## [0.0.13] - 2025-09-21

### Added

- Support for Kilo Code. Thank you [@shahrukhkhan489](https://github.com/shahrukhkhan489) with [#394](https://github.com/github/spec-kit/pull/394).
- Support for Auggie CLI. Thank you [@hungthai1401](https://github.com/hungthai1401) with [#137](https://github.com/github/spec-kit/pull/137).
- Agent folder security notice displayed after project provisioning completion, warning users that some agents may store credentials or auth tokens in their agent folders and recommending adding relevant folders to `.gitignore` to prevent accidental credential leakage.

### Changed

- Warning displayed to ensure that folks are aware that they might need to add their agent folder to `.gitignore`.
- Cleaned up the `check` command output.

## [0.0.12] - 2025-09-21

### Changed

- Added additional context for OpenAI Codex users - they need to set an additional environment variable, as described in [#417](https://github.com/github/spec-kit/issues/417).

## [0.0.11] - 2025-09-20

### Added

- Codex CLI support (thank you [@honjo-hiroaki-gtt](https://github.com/honjo-hiroaki-gtt) for the contribution in [#14](https://github.com/github/spec-kit/pull/14))
- Codex-aware context update tooling (Bash and PowerShell) so feature plans refresh `AGENTS.md` alongside existing assistants without manual edits.

## [0.0.10] - 2025-09-20

### Fixed

- Addressed [#378](https://github.com/github/spec-kit/issues/378) where a GitHub token may be attached to the request when it was empty.

## [0.0.9] - 2025-09-19

### Changed

- Improved agent selector UI with cyan highlighting for agent keys and gray parentheses for full names

## [0.0.8] - 2025-09-19

### Added

- Windsurf IDE support as additional AI assistant option (thank you [@raedkit](https://github.com/raedkit) for the work in [#151](https://github.com/github/spec-kit/pull/151))
- GitHub token support for API requests to handle corporate environments and rate limiting (contributed by [@zryfish](https://github.com/@zryfish) in [#243](https://github.com/github/spec-kit/pull/243))

### Changed

- Updated README with Windsurf examples and GitHub token usage
- Enhanced release workflow to include Windsurf templates

## [0.0.7] - 2025-09-18

### Changed

- Updated command instructions in the CLI.
- Cleaned up the code to not render agent-specific information when it's generic.

## [0.0.6] - 2025-09-17

### Added

- opencode support as additional AI assistant option

## [0.0.5] - 2025-09-17

### Added

- Qwen Code support as additional AI assistant option

## [0.0.4] - 2025-09-14

### Added

- SOCKS proxy support for corporate environments via `httpx[socks]` dependency

### Fixed

N/A

### Changed

N/A
