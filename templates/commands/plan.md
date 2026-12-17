---
description: Run the planning workflow, using the plan template to produce the design documents.
handoffs:
  - label: Create Tasks (Stage 5)
    agent: speckit.tasks
    prompt: Break the plan into tasks
    send: true
  - label: Create Checklist
    agent: speckit.checklist
    prompt: Create a checklist for the following domain...
scripts:
  sh: scripts/bash/setup-plan.sh --json
  ps: scripts/powershell/setup-plan.ps1 -Json
agent_scripts:
  sh: scripts/bash/update-agent-context.sh __AGENT__
  ps: scripts/powershell/update-agent-context.ps1 -AgentType __AGENT__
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

### Workflow Context (Unifyr Process)

This is **Stage 4 (Planning)** of the Unifyr process:

- **Team**: Engineering only
- **Prerequisites**:
  - spec.md exists and has been clarified until `/speckit.clarify` reports nothing **Not reached** (Stage 2). Not enforced: step 2 warns if it hasn't.
  - A finalized charter.md is required before this command can produce a plan. Run `/speckit.charter` first (Stage 3) for a thorough result, or let this command create one inline (Phase -1) if it's missing or incomplete — see step 2. The Engineering Charter holds the architecture decisions and implementation rules. The plan must follow them for its technology choices, architecture, and migration approach.
- **Output**: plan.md with the technical architecture, testing scenarios, and design documents, all based on the charter
- **Next step**: `/speckit.tasks` (Stage 5 - Engineering)

## Outline

1. **Setup**: Run `{SCRIPT}` from repo root and parse JSON for FEATURE_SPEC, IMPL_PLAN, SPECS_DIR, BRANCH, CHARTER, PLAN_MODE, PLAN_BACKUP. If the user input contains `--fresh`, add `--fresh` (bash) or `-Fresh` (PowerShell) to the script call, and leave that word out when reading the rest of the input. `CHARTER` is the absolute path to this work's Engineering Charter (beside project.md when in a project, else in the feature dir). The script also emits a `CONSTITUTION` field as a deprecated alias of the same path, and resolves a legacy `constitution.md` automatically when no `charter.md` exists yet. For single quotes in args like "I'm Groot", use escape syntax: e.g 'I'\''m Groot' (or double-quote if possible: "I'm Groot").

1b. **New plan or update** (from `PLAN_MODE`):

- **`new`**: there was no plan, so `plan.md` is the blank template. Run every step below.
- **`update`**: `plan.md` already exists and the script left it alone. It holds decisions and answers from earlier runs. Read it first, then:
  - Keep every recorded decision, answer, count, name and date, and every Sign-Off row, unless this run changes it.
  - Redo only what is open: Existing Behaviour Check rows still **Ask the team** (the team's answer should now be in the spec's Clarifications) or with no decision; Existing Implementation Reconciliation rows with no decision; Production Check rows **Waiting for results**; awkward set-ups with no decided outcome; Rollout Safety rows not confirmed or missing a detail.
  - Compare the plan's **Spec Version** with the spec's current version. If the spec has changed, re-check the parts of the plan that depend on what changed, including steps 4c to 4e for any new or changed rule, and update the Spec Version.
  - Do what the user input asks for.
  - Do not ask again a question the plan already answers, unless the spec changed what it depends on.
  - If the plan was made from an older template and is missing a section (for example Production Check or Rollout Safety), add the section from the template and fill it.
  - If a decision changes, set the Sign-Off rows it affects back to Pending, and say so in the report.
  - In the report, list what this run changed in the plan, and what it left as it was.
- **`fresh`**: the user asked to start again. The old plan was saved to `PLAN_BACKUP`, and `plan.md` is the blank template. Run every step below. Tell the user where the backup is.

2. **Verify prerequisites**:
   - **Charter finalized**: Check if the file at `CHARTER` (from step 1) exists and is finalized
     - If found AND no remaining placeholder tokens (`[ALL_CAPS]`): proceed normally.
     - If found BUT has remaining placeholder tokens: WARN "Charter exists but is incomplete (N placeholders remain). Would you like to complete it now with a quick Q&A? (yes/no)"
       - If yes: Execute **Phase -1** (see below).
       - If no: ERROR "Charter must be finalized before planning. Run /speckit.charter first."
     - If NOT found: WARN "No charter found. A charter is required before planning. Would you like to create one now with a quick Q&A? (yes/no)"
       - If yes: Execute **Phase -1** (see below).
       - If no: ERROR "Charter must be finalized before planning. Run /speckit.charter first."
     - If found but Sign-Off section shows "Pending": WARN "Charter not yet signed off - consider finalizing before proceeding"
   - **Spec sign-off check** (advisory): Check spec Sign-Off table status
     - If not signed off: WARN "Spec not yet signed off - plan may need revision after sign-off"
   - **Clarify check** (advisory): read the spec's `## Clarifications` section and find the most recent `- Still to clarify:` line (the one under the latest `### Session` date).
     - Line says `none`: proceed. Record `Complete` as the plan's **Clarify Status**.
     - Line lists topics: WARN "The last `/speckit.clarify` run did not reach these topics: <list>. Run `/speckit.clarify` again before planning, so Product, Engineering and QA decide them together. Questions skipped now tend to come back during analyze or implement, when they cost more to answer." Record `Topics not reached: <list>` as the plan's **Clarify Status**.
     - No `## Clarifications` section: WARN "This spec has not been through `/speckit.clarify`." Record `Not run`.
     - A Clarifications section but no `Still to clarify:` line (clarified before this line existed): WARN "Cannot tell whether clarification is finished. Consider running `/speckit.clarify` once more; it will say if anything important is left." Record `Unknown`.
     - This check does not stop the plan. After warning, continue. Repeat the warning in the final report so it is not lost.
   - **Check for project context**: Determine if feature is part of a project
     - Check if current directory is under `specs/project-<name>/`
     - If project.md exists, load and apply project context (see step 2b)

2b. **Load project.md** (if feature is part of a project):

- Read `specs/project-<name>/project.md`:
  - **Shared Constraints** → Validate plan doesn't violate these constraints
  - **Shared Tech Decisions** → Inherit stack choices (if defined at project level)
  - **Out of Scope** → Ensure plan doesn't include any excluded items
  - **Jira Integration** → Use Epic key for linking
- Add "Project Alignment" check to plan validation:
  - Plan MUST NOT include features listed in project Out of Scope
  - Plan MUST respect Shared Constraints
  - Plan SHOULD inherit Shared Tech Decisions unless spec explicitly overrides

3. **Load context**: Read FEATURE_SPEC and the charter at `CHARTER`. Load IMPL_PLAN template (already copied).

3b. **Apply the charter to plan decisions**: The charter contains the architecture decisions and implementation rules. These MUST drive the plan, not just act as a compliance gate. As you fill each plan section, use the charter to:

- **Technical Context**: Inherit technology choices, framework preferences, and constraints from the charter. If it specifies storage decisions, reflect those in the Storage field. (Testing is not a charter concern — see Testing Scenarios below.)
- **Project Structure**: Follow the charter's architecture and modularity decisions (e.g., "Library-First", "microservices", "monolith") when choosing the project layout.
- **Testing Scenarios**: Strict TDD is a pipeline invariant, independent of the charter — design tests so they are authored and FAIL before implementation, and structure the plan so `/speckit.tasks` can order test tasks before their implementation tasks. Test *types* and emphasis (integration-first vs unit-first, mock vs real dependencies, coverage) are applied as sensible defaults for the stack — never defer or skip test-first ordering. (Genuine spikes can waive TDD at tasks/implement time via `--spike`.) Check the repo's own agent guidance file (CLAUDE.md, AGENTS.md, or equivalent) for existing test-case guidance and apply it here rather than inventing conventions — spec-kit stays stack-agnostic.
- **Migration Plan**: Follow the charter's versioning and migration decisions (e.g., "reversible migrations required", "API version coexistence period").
- **Phase structure**: If the charter defines observability, security, or UX/design requirements, ensure the plan includes tasks that address them.

   The charter goes beyond the agent file (which holds product facts that apply to everything). It records decisions specific to this initiative that the plan must incorporate, not just validate against.

4. **Scope alignment check**: Before proceeding with planning:
   - Extract all user stories from spec.md
   - Verify plan will address each story
   - If plan would add features beyond spec scope:
     - WARN "Plan would exceed spec scope"
     - List the additional features
     - Recommend: "Amend spec.md first and get Product sign-off before continuing"
     - Allow user to confirm they want to proceed anyway

4b. **Existing implementation reconciliation (POC / prior art)**: The check in step 4 only catches the plan growing past the spec. This step catches the other direction: code that already exists and is bigger than, or different from, the spec. You cannot reliably detect a POC from the repo, so **ask**.

- **Find out if one exists (always)**: Read the spec's "Existing Implementation / Prior Art" section. If it names a POC, prototype, or existing code, use it. If it is blank or missing, ask the engineer: "Is there a POC, prototype, or existing code for this feature? Give me the repo, branch, or path, or say none." Record the answer in the plan, including "none". Never skip the question. You may suggest likely candidates you noticed (for example a recent branch or a folder named for the feature) but never assume one is the POC.
- **If none**: Write "No existing implementation" in the plan's Existing Implementation Reconciliation section and move on.
- **Inventory**: List every user-visible capability, endpoint, screen, field, rule, and integration in the existing code. Read the code. Do not rely on the spec, the POC's README, or the engineer's description.
- **Classify** each item against spec.md:
  - **In spec**: traces to a numbered requirement or acceptance criterion. Name it.
  - **Not in spec**: the code has it, the spec does not mention it.
  - **Contradicts spec**: the code does it differently from the spec.
  - **In spec, not built**: the spec requires it, the code lacks it. (Informational: this is normal build work, no decision needed.)
- **Ask the engineer, one item at a time**: For each **Not in spec** and **Contradicts spec** item, ask one question. Lead with what the POC actually does, in concrete terms (for example "The POC emails the user after 48 hours; the spec says 24"), then the options:
  - **Remove**: strip it from the existing code. The plan and tasks include the removal.
  - **Defer**: leave out of this release. Record it as out of scope.
  - **Add to spec**: Product must amend spec.md and sign off first (same rule as step 4).

  Give a recommended option with a one-line reason. Default recommendation is **Remove** unless the spec is the thing that is wrong. Never keep an extra by silence: "it already works" is not a reason to ship it. Wait for the answer before the next item. Do not finalize the plan with unresolved items.
- **Record**: Write the table and decisions into the plan's Existing Implementation Reconciliation section. Items marked **Remove** become explicit tasks in `/speckit.tasks`.

4c. **Existing behaviour check (always run)**: Step 4b covers code written *for* this feature. This step covers code that already exists in the product and that the spec makes rules about: statuses, permissions, roles, money, who can see what. If the spec says "Withdrawn is permanent" but an existing admin endpoint lets an admin change Withdrawn back to Opted in, that conflict must surface now, not during `/speckit.implement`. Unlike a POC, this code can be found by searching the repo, so search; do not ask whether it exists.

- **List the spec's rules about existing things**: go through the Functional Requirements, Key Entities, Acceptance Scenarios and Edge Cases. Pick out each rule about something that already exists in the product (an entity, a status and its allowed changes, a role or permission, an endpoint, a screen, a calculation). Rules with words like *must*, *never*, *only*, *permanent*, *cannot* and *all* matter most. Start with rules about money, permissions and data visibility.
- **Find the current behaviour**: search the code for each one (the entity or status name, the endpoint, the permission check). Read the code that enforces it. Also look for existing tests and QA scenarios that assume the current behaviour: they will break or need changing. Read the code; do not rely on docs, tickets or the engineer's memory.
- **Classify** each rule:
  - **Matches**: the code already behaves as the spec says.
  - **Spec changes it on purpose**: the code differs, and the spec says plainly that this feature changes it. Normal build work, no decision needed.
  - **Contradicts spec**: the code differs, and the spec does not say it is changing it.
  - **Not found**: nothing in the code yet. Normal build work.
- **Ask the engineer, one item at a time**: for each **Contradicts spec** row, lead with both sides in concrete terms, naming the code (for example "The spec says Withdrawn is permanent (Enrollment entity). The admin status endpoint allows Withdrawn → Opted in, and an existing test expects re-enrolment."), then the options:
  - **Change the code**: the spec is right. The plan and tasks include the change and the tests that must be updated.
  - **Fix the spec**: the current behaviour is right. Product must amend spec.md and sign off first (same rule as step 4).
  - **Ask the team**: it is a product decision the engineer should not make alone. Stop planning this item and recommend `/speckit.clarify` so Product, Engineering and QA decide it together.

  Give a recommended option with a one-line reason. Default to **Change the code** when the spec's rule protects money, permissions or data visibility. If existing customers or data depend on the current behaviour, say so: that is an Adoption & Rollout question too. Wait for the answer before the next item. Every **Contradicts spec** row needs one of the three decisions before the plan is finished. "Ask the team" is a valid decision for now, but `/speckit.tasks` will stop until the team has answered it and the row is re-decided. To re-decide it, run `/speckit.plan` again (it updates the existing plan and keeps every other answer), or edit the row in plan.md.
- **Keep it bounded**: check the rules the spec makes, not the whole product. List the rules you checked, so a reviewer can see what was and was not covered.
- **Record**: write the table and decisions into the plan's Existing Behaviour Check section. Rows decided **Change the code** become tasks in `/speckit.tasks`.

4d. **Production check (look at production first)**: Step 4c reads the code. The code and the test data do not show how customers have actually set things up. A check written from the code alone can reject set-ups that only exist in production. Before designing the change, find out how customers use the thing it changes.

- **Which changes count**: every change in this plan to something existing customers already see or do. That includes every 4c row that is **Spec changes it on purpose** or decided **Change the code**, and any other change you find. Examples: a new required-field check, a new validation rule, a size or rate limit, a new permission check, a refused login, a change to how a stored setting is read, removing or rewriting content customers saved. If you are not sure, it counts.
- **Does not count**: a brand-new capability behind its own feature flag that is off for everyone, even when it sits on an existing screen. The flag already controls who sees it. Its flag must still exist, off, in the production config of every region. If the new capability reads existing data (for example a partner's tier), still note in the Production Check the data states it must handle (for example partners with no tier), so they get test scenarios.
- **If nothing counts**: write "Not needed: no change to existing behaviour (<reason>)" in both the Production Check and Rollout Safety sections, and go to step 5.
- **What to look at**, for each change that counts:
  - **Configuration**: how customers have set it up. For forms and fields: required, read-only, display conditions, fields that exist for a flow but are not on its form.
  - **Data states**: existing records the change would treat differently: empty values, old values, records created before a rule existed.
  - **Usage**: how many customers are **exposed** (they have the set-up) and how many are **active** (they used it in the last 30 days). Where possible, also count the requests or records the new rule would have treated differently in that time (for example "leads registered with the hidden required field empty"), and how often that happens per day. The rate matters for how long log-only runs and for any alert.
  - **Regions**: each production region separately (for example US and EU). They have different customers and can be set up differently.
- **Look in the census first**: if the charter (`CONFIG_CENSUS`) or the repo's agent guidance file (CLAUDE.md, AGENTS.md) names a configuration census, read it before writing any query. A census is a read-only, regularly refreshed export of how each customer has set up the product, kept outside production. Reading it is not querying production. Read its README first, and search its files rather than opening large ones whole.
  - Fill in what it covers yourself: counts per region, the customers it lists (by id, and by name only if the census or the guidance file allows names), and 30-day usage where it shows it. Record the census file and its date (the date of its latest export, not today's date) in the row, and put `census` in **Run by**.
  - The census is up to one refresh old, and it may not cover the setting or the data states this change needs. For anything it does not cover, say "census: not covered" and write the queries below. Never guess a count it does not give.
  - If a census was named but cannot be read, say so and carry on with the queries.
- **Write the queries**: for what the census does not cover (or when there is no census), draft read-only queries (SELECT only) that return counts and customer or partner ids, never their data. Do not query production yourself. Give the queries to the engineer with the read-only route the charter names (if any). Never change production while looking.
- **Record**: for each change: what was looked at, the date, the counts per region, the query, census file (or a link to where it is saved, so it can be run again before the flag is turned on), and who ran it. Before a flag is turned on, read the census again or re-run the query: the counts in the plan date from planning. Do not paste customer data, partner data or values users typed into the plan. If the engineer can run the queries now, wait for the counts. If not, record the row as **Waiting for results** and carry on; the engineer fills in the counts in plan.md later. If a query cannot be run at all, record **Could not check** with the reason.
- **Use what you found**:
  - **A set-up the spec gives no outcome for** (for example a required field that is hidden, so nobody can fill it in): stop on this change. Describe the set-up and the counts, and recommend `/speckit.clarify` so Product, Engineering and QA decide what should happen to it. Do not guess the expected result.
  - **A working flow that will stop working for exposed customers** (for example emailed links that will fail): say so, with the counts, and ask the engineer: "Is there a way to make this change without breaking them?" Record the answer. If the answer changes what the spec asks for, recommend `/speckit.clarify`.
  - **Exposure the spec does not expect**: if the counts are larger than the spec's Adoption & Rollout section expects, or that section gives no number, show the counts and recommend `/speckit.clarify` so the cohort is a decision on the record.
  - Add each awkward set-up whose outcome is decided to the Testing Scenarios (step 6), so the tests cover what production actually holds.

4e. **Rollout safety: log-only or fast track**: A change that enforces more can break customers on its first day, before anyone notices. For each change that counts in step 4d, classify it and show the engineer the table. Ask the engineer to confirm or correct each row, one at a time, before moving on.

- **Security fix**: the change closes a security hole. → **Fast track**: it ships enforcing, because log-only would leave the hole open. A security fix is usually also stricter; when it is both, it is a security fix once the engineer confirms.
- **Stricter**: the change enforces more or makes something stricter, and is not a security fix: a new required-field check, a new validation rule, a tighter size or rate limit, a new or narrower permission check, a narrower set of accepted values, removing content customers saved. → **Log-only first**. A stricter change marked **Could not check** in step 4d is always log-only first.
- **Not stricter**: nothing is rejected, refused, blocked or removed that was allowed before. → **None**. Step 4d still applies.

**Team-wide settings**: the charter should name the log-only prefix (`LOG_ONLY_PREFIX`), the fast-track prefix (`ENFORCED_PREFIX`), how lines are counted (`LOG_COUNT_METHOD`), how long log-only runs (`LOG_ONLY_DURATION`) and who turns flags on (`FLAG_TURN_ON_OWNER`). For each one the charter leaves as `TODO(...)` or does not mention, ask the engineer for this feature, one question each, suggesting the default given below. Record the answers in the plan.

**Log-only first** means one flag and one deploy. The new rule ships behind a feature flag that makes it live. The flag is off on release, so the rule only reports: when it would block or reject something, it writes a log line and carries on as before. Nothing is blocked. When the log shows no wrong rejections, the flag is turned on and the rule enforces, with no new code or deploy. The log-only line is written only while the flag is off. A clean-up later removes the flag and the log-only branch. For each log-only row, record:

- **Flag**: its code name. It must exist in the production config of every region and be off in all of them. If the flag is missing from a region's config, the code must treat it as off (log-only). It must also be settable in the test environment, so QA can test both states.
- **Log line**: written at the level production actually keeps (check the repo's agent guidance file; it is often ERROR). If ERROR lines page someone on call in this product, agree with the engineer how log-only lines are kept out of paging (for example a paging filter that excludes the prefix), and record it. The line starts with the log-only prefix (default `LOG_ONLY_REJECT <check-name>`). It includes the customer id, the request or trace id, the rule that failed and the names of the fields or settings involved. It never includes values users typed.
- **How lines are counted**: how someone answers "how many requests would have been rejected, and for which customers" without reading logs by hand. For example a log metric filter (a saved rule in the log tool that counts lines matching the prefix) in each region, or a saved log query anyone can run.
- **How long**: at least one release. If step 4d shows a low rate, one release may show nothing: set a longer time or a minimum number of requests seen, using the rate from step 4d.
- **Turning it on**: who reviews the log lines against step 4d's counts, who confirms there are no wrong rejections (a line where the input was valid), and who turns the flag on (with Product, if customers will notice). Names or roles are fine. Say whether the flag is turned on in all regions together or region by region. Give the target as a date, or as "release + N days" when the release date is not known yet.
- **Rolling back**: turn the flag off. No deploy needed.

**Fast track** means the fix ships enforcing, so step 4d is the main check before release. For each fast-track row, record:

- **Log line**: every time the new rule blocks, refuses or removes something. Same level and fields as log-only lines, but its own prefix (default `ENFORCED_REJECT <check-name>`), so real refusals are never mixed up with log-only "would have rejected" lines.
- **Alert**: on that log line, in every region, live when the release goes out. Alert thresholds are owned by the regression process, not by this plan: record who sets it, and give them step 4d's exposure counts and daily rate, so an alert means more customers are affected than expected.
- **Watcher**: a named person (a name, not a role) who checks the alert and the count when traffic first reaches the change, and can act on it. Record a watch time in each region's working hours. A weekend release reaches real traffic on the next working morning in each region, which is a different time in the US and in Europe.
- **Flag**: on at release, so the rule can be switched off without a deploy. If the flag is missing from a region's config, the code must treat it as on (enforcing), so the hole stays closed. Switching it off reopens the hole, so record who makes that call. Once the fix has run cleanly, a clean-up removes the flag.
- **Browser-only changes** (for example a change that only affects what the page shows): there is no server log line to alert on. Say so. Step 4d has to find the affected customers, and the watcher checks their pages after release.

Record the table and these details in the plan's Rollout Safety section. `/speckit.tasks` stops on a row with no confirmed classification, or a log-only or fast-track row with a detail missing.

5. **Execute plan workflow**: Follow the structure in IMPL_PLAN template to:
   - Fill Technical Context — based on charter decisions (see step 3b), mark genuine unknowns as "NEEDS CLARIFICATION"
   - Fill Charter Check section from the charter (both compliance gates AND decisions that shaped the plan)
   - Evaluate gates (ERROR if violations unjustified)
   - Phase 0: Generate research.md (resolve all NEEDS CLARIFICATION)
   - Phase 1: Generate data-model.md, contracts/, quickstart.md, migration plan — all based on the charter's decisions and rules
   - Phase 1: Update agent context by running the agent script
   - Re-evaluate Charter Check post-design — verify the design still aligns with charter decisions

6. **Generate Testing Scenarios**: For each user story:
   - Extract acceptance criteria from spec.md
   - Generate happy path test scenarios
   - Generate edge case test scenarios
   - Generate error handling test scenarios
   - Add a scenario for each awkward set-up the Production Check (step 4d) found, with the outcome the spec decides for it
   - For each log-only row in Rollout Safety (step 4e): flag off, input the rule would reject (the request passes and the log line is written); flag off, valid input (no log line); flag on (the request is rejected, and no log-only line is written)
   - For each fast-track row: flag on (the request is refused and the line is written); flag off (the old behaviour comes back)
   - Add to plan.md "Testing Scenarios" section

7. **Initialize Sign-Off table** in plan.md with "Pending" statuses (new or fresh plans only; in update mode, keep it as step 1b says)

8. **Fill Spec Reference section** in plan.md:
   - Link to source spec.md
   - Record spec version from changelog
   - Update Scope Alignment Check checkboxes

9. **Stop and report**: Command ends after Phase 2 planning. Report branch, IMPL_PLAN path, and generated artifacts. If the Clarify Status is anything other than `Complete`, repeat the clarify warning from step 2 at the end of the report.
   - Include summary of Testing Scenarios generated
   - Production Check: rows with counts, rows **Waiting for results**, rows **Could not check**
   - Rollout Safety: how many changes are log-only, fast track or none
   - Note Sign-Off status (all Pending for new plans)

## Phases

### Phase -1: Charter Creation (auto-triggered, optional)

This phase runs a shorter version of `/speckit.charter` inline when no charter exists or the charter is incomplete. It lets planning continue without running a separate command. The charter it produces holds the architecture decisions and implementation rules that the plan must follow, not just check against.

1. Load the seed template at `memory/charter.md`
2. **Codebase scan**: Scan repo root for technical signals across the 10-category taxonomy (Code Quality, Architecture, Observability, CI/CD, Security, Versioning, Simplicity, Migration, i18n, UX & Design Inputs). Classify each as Detected / Partial / No Signal. **Testing is not a charter category** — strict TDD is a pipeline invariant, so never scan for or ask about it. **UX & Design Inputs is optional** — classify No Signal and skip for API/backend/infra work with no user-facing surface.
3. Present scan results table to user.
4. **Q&A loop**: Ask up to 8 targeted questions (one at a time) following the same format as `/speckit.charter` Step 3 (multiple-choice with recommended option, or short-answer with suggestion). Record answers in working memory. **Do NOT ask about testing** — test timing (strict TDD) is fixed pipeline-wide and test type/coverage default sensibly for the stack; the charter never owns testing.
5. **Free-text additions**: Prompt user for any additional principles.
6. **Draft and write charter**: Synthesize scan + Q&A + free-text and write the completed charter to the resolved `CHARTER` path (beside project.md when in a project, else in the feature dir). Never overwrite the seed template at `memory/charter.md`.
7. **Add Sign-Off section** with Pending statuses.
8. Report: "Charter v1.0.0 created. Proceeding to planning..."
9. Continue to Step 3 (Load context).

**Note**: Phase -1 does NOT run consistency propagation or the sync impact report. For a full validation pass, run `/speckit.charter` separately.

### Phase 0: Outline & Research

1. **Extract unknowns from Technical Context** above:
   - For each NEEDS CLARIFICATION → research task
   - For each dependency → best practices task
   - For each integration → patterns task

2. **Generate and dispatch research agents**:

   ```text
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [what was chosen]
   - Rationale: [why chosen]
   - Alternatives considered: [what else evaluated]

**Output**: research.md with all NEEDS CLARIFICATION resolved

### Phase 1: Design & Contracts

**Prerequisites:** `research.md` complete

1. **Extract entities from feature spec** → `data-model.md`:
   - Entity name, fields, relationships
   - Validation rules from requirements
   - State transitions if applicable

2. **Generate API contracts** from functional requirements:
   - For each user action → endpoint
   - Use standard REST/GraphQL patterns
   - Output OpenAPI/GraphQL schema to `/contracts/`

3. **Generate Migration Plan**: For each breaking change or new capability:
   - Identify affected consumers (APIs, DB schemas, config formats, user-facing interfaces)
   - Define migration strategy: backwards-compatible rollout, feature flags, deprecation timeline
   - If DB changes: require reversible migrations (up + down)
   - If API changes: define version coexistence period
   - Output to "Migration Plan" section in plan.md

4. **Agent context update**:
   - Run `{AGENT_SCRIPT}`
   - These scripts detect which AI agent is in use
   - Update the appropriate agent-specific context file
   - Add only new technology from current plan
   - Preserve manual additions between markers

**Output**: data-model.md, /contracts/*, quickstart.md, agent-specific file

## Key rules

- Use absolute paths
- ERROR on gate failures or unresolved clarifications
