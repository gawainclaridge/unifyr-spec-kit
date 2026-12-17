<!--
  ARTIFACT STABILITY: Stable
  This plan must NOT exceed the scope of the referenced specification.
  If technical planning reveals need for scope expansion, STOP and amend spec.md first.
  Changes require spec review if scope is affected.
-->

# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]
**Input**: Feature specification from `/specs/[###-feature-name]/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Spec Reference

**Source Specification**: `/specs/[###-feature-name]/spec.md`
**Spec Version**: [Version from spec changelog]
**Spec Sign-Off Date**: [Date spec was signed off, or "Pending"]
**Clarify Status**: [Complete | Topics not reached: <list> | Not run | Unknown — from the spec's latest "Still to clarify" line]

### Scope Alignment Check

- [ ] All plan items trace to requirements in spec.md
- [ ] No features added beyond spec scope
- [ ] If scope expansion needed: spec.md amended and re-approved

> **WARNING**: If this plan requires features not in the spec, STOP and update the spec first.
> Get Product sign-off on spec changes before continuing with planning.

## Existing Implementation Reconciliation

<!--
  Fill when a POC, prototype, or existing code covers this feature.
  Otherwise write "No existing implementation" and delete the table.
  Inventory the code itself, not the spec or the POC's README.
-->

**Existing implementation**: [path/repo/branch, or "No existing implementation"]

| Capability in existing code | Spec requirement | Status | Decision | Reason |
|-----------------------------|------------------|--------|----------|--------|
| [e.g., Bulk CSV import] | [none] | Not in spec | Remove / Defer / Add to spec | [why] |
| [e.g., Email sent at 48h] | [FR-004 says 24h] | Contradicts spec | Remove / Defer / Add to spec | [why] |
| [e.g., Reward balance screen] | [FR-002] | In spec | Keep | |

- [ ] Every "Not in spec" and "Contradicts spec" row has a decision
- [ ] "Add to spec" rows: spec.md amended and Product sign-off recorded
- [ ] "Remove" rows appear as tasks in tasks.md

## Existing Behaviour Check

<!--
  Rules the spec makes about things that already exist in the product
  (statuses, permissions, roles, money, visibility), compared with what
  the code does today. Always filled. Read the code, not the docs.
-->

| Spec rule | Current behaviour (code / tests) | Status | Decision | Reason |
|-----------|----------------------------------|--------|----------|--------|
| [e.g., Enrollment: Withdrawn is permanent] | [Admin status endpoint allows Withdrawn → Opted in; an existing test expects re-enrolment] | Contradicts spec | Change the code / Fix the spec / Ask the team | [why] |
| [e.g., FR-012: only approvers can Approve] | [Approve button hidden for non-approvers] | Matches | | |

**Rules checked**: [list, so a reviewer can see what was and was not covered]

- [ ] Every "Contradicts spec" row has a decision
- [ ] "Fix the spec" rows: spec.md amended and Product sign-off recorded
- [ ] "Ask the team" rows: resolved through `/speckit.clarify`, then re-decided here
- [ ] "Change the code" rows appear as tasks in tasks.md, with the tests that must change

## Production Check

<!--
  How customers use what this plan changes, measured in production (read-only).
  Fill for every change to existing behaviour (see /speckit.plan step 4d). If nothing counts, write
  "Not needed: no change to existing behaviour (<reason>)" here and in Rollout Safety, and delete both tables.
  Counts and customer or partner ids only: never their data, and never values users typed.
  "Exposed" = has the set-up. "Active" = used it in the last 30 days.
  If a configuration census covers the change, use it first: give the census file and its export date,
  and "census" in Run by. Anything it does not cover says "census: not covered" and gets a query.
  A row still "Waiting for results" is filled in when the counts arrive: edit it here, or run
  /speckit.plan again (it updates this plan and keeps every other answer).
-->

| Change | What was looked at | Date | US | EU | Query, census file (or link) | Run by |
|--------|--------------------|------|----|----|------------------------------|--------|
| [e.g., Lead registration: new required-field check] | [Forms with a required field that is hidden or not on the form; leads registered with it empty, last 30 days] | [YYYY-MM-DD] | [N exposed, M active, R a day] | [N exposed, M active, R a day] | [link to saved query] | [name] |
| [e.g., Turn a setting on by default] | [Customers with the setting off today] | [census export date] | [N customers: ids] | [N customers: ids] | [census file, e.g. us/settings.csv] | census |
| [e.g., ...] | | | | | | Could not check: [reason] / Waiting for results |

**Awkward set-ups found**: [each set-up, its counts, and the outcome the spec decides for it (added to Testing Scenarios), or "sent to /speckit.clarify"]

**Flows that stop working for exposed customers**: [none, or the flow, the counts, and the answer to "is there a way to avoid this?"]

- [ ] Every change to existing behaviour has a row
- [ ] No row is "Waiting for results"
- [ ] Every awkward set-up has a decided outcome
- [ ] Exposure matches the spec's Adoption & Rollout section, or went to `/speckit.clarify`

## Rollout Safety

<!--
  For each change in the Production Check: Fast track (security fix: ships enforcing, with an alert),
  Log-only first (makes something stricter; always when "Could not check"), or None (nothing stricter).
  Security fix wins when a change is both.
-->

| Change | Classification | Flag | Confirmed by |
|--------|----------------|------|--------------|
| [e.g., Lead registration: new required-field check] | Fast track / Log-only first / None | [flag code name] | [engineer] |

**Settings used** (from the charter, or asked for this feature): log-only prefix [..], fast-track prefix [..],
counting [..], duration [..], flag turn-on owner [..]

### Log-only details *(one block per log-only row; delete if none)*

- **Change**: [name]
- **Flag**: [code name]; in the production config of every region, off in all; missing = off; settable in the test environment
- **Log line**: [level, e.g. ERROR] `[LOG-ONLY PREFIX] <check-name>` with customer id, request or trace id, rule, field or setting names. No user-typed values. Written only while the flag is off. Paging: [not paged / how it is kept out of paging]
- **How lines are counted**: [metric filter / saved query, per region, and where it lives]
- **How long**: [at least one release; longer, or a minimum number of requests, when the rate is low]
- **Turning it on**: reviewed by [name/role]; "no wrong rejections" confirmed by [name/role]; turned on by [name/role, with Product if customers will notice]; [all regions together / region by region]; target [YYYY-MM-DD or release + N days]
- **Rolling back**: turn the flag off (no deploy)

### Fast-track details *(one block per security fix; delete if none)*

- **Change**: [name]
- **Log line**: [level] `[ENFORCED PREFIX] <check-name>` each time the rule blocks, refuses or removes something
- **Alert**: [where, in every region]; threshold set by [regression process owner], given the Production Check counts and rate
- **Watcher**: [a named person], checking at [time in US working hours] and [time in EU working hours] after release
- **Flag**: [code name], on at release, missing = on; switching it off reopens the hole, decided by [name/role]; clean-up target [date or release + N days]
- **Browser-only?** [No / Yes: no server log line; the watcher checks the pages of the customers found]

- [ ] Every row has a confirmed classification
- [ ] Every log-only and fast-track row has all its details

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure below is only a guide.
-->

**Language/Version**: [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]  
**Primary Dependencies**: [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]  
**Storage**: [if applicable, e.g., PostgreSQL, CoreData, files or N/A]  
**Testing**: [e.g., pytest, XCTest, cargo test or NEEDS CLARIFICATION]  
**Target Platform**: [e.g., Linux server, iOS 15+, WASM or NEEDS CLARIFICATION]
**Project Type**: [single/web/mobile - determines source structure]  
**Performance Goals**: [domain-specific, e.g., 1000 req/s, 10k lines/sec, 60 fps or NEEDS CLARIFICATION]  
**Constraints**: [domain-specific, e.g., <200ms p95, <100MB memory, offline-capable or NEEDS CLARIFICATION]  
**Scale/Scope**: [domain-specific, e.g., 10k users, 1M LOC, 50 screens or NEEDS CLARIFICATION]

## Charter Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*
*The Engineering Charter shapes this plan's decisions, not just its compliance gates.*

### Decisions That Shaped This Plan

<!-- List the architectural decisions and implementation principles from the charter
     that influenced this plan's technology choices, architecture, and
     migration approach. For each one, show which plan choice it led to. -->

| Charter Decision | How It Shaped This Plan |
|-----------------------|------------------------|
| [e.g., "Library-First architecture"] | [e.g., "Project structure uses standalone library modules"] |
| [e.g., "PostgreSQL for all storage"] | [e.g., "Data model targets Postgres with Alembic migrations"] |

### Compliance Gates

[Gates determined based on charter file]

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Migration Plan

<!--
  Required if any breaking changes or schema migrations are introduced.
  Populated during Phase 1 of /speckit.plan.
  Leave empty if no breaking changes or migrations are needed.
-->

| Change | Affected Consumers | Strategy | Rollback Plan |
|--------|--------------------|----------|---------------|

## Complexity Tracking

> **Fill ONLY if Charter Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |

## Testing Scenarios

<!--
  Define testing scenarios for each unit of work.
  Strict TDD is mandatory: these scenarios become test tasks that are authored first and must
  FAIL before implementation. QA should review and extend these during Stage 4 (Planning).
  These scenarios inform the task breakdown in /speckit.tasks (tests ordered before implementation).
-->

### User Story 1: [Title from spec]

**Happy Path Tests:**

1. **Scenario**: [Description]
   - **Given**: [Precondition]
   - **When**: [Action]
   - **Then**: [Expected result]

**Edge Case Tests:**

1. **Scenario**: [Description]
   - **Given**: [Edge condition]
   - **When**: [Action]
   - **Then**: [Expected handling]

**Error Handling Tests:**

1. **Scenario**: [Description]
   - **Given**: [Error condition]
   - **When**: [Action]
   - **Then**: [Graceful failure behavior]

### User Story 2: [Title from spec]

[Same structure as above...]

---

## Sign-Off *(advisory)*

<!--
  Track team approvals for this implementation plan.
  Sign-off is advisory and does not block workflow progression.
-->

| Stage | Team | Approver | Date | Status |
|-------|------|----------|------|--------|
| Plan Draft | Engineering | | | Pending |
| Plan Review | QA | | | Pending |
| Charter Check | Engineering | | | Pending |
| Final Sign-Off | All | | | Pending |
