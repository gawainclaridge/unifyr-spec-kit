<!--
  ARTIFACT STABILITY: Very Stable
  This specification defines what to build and why.
  Post sign-off changes require re-approval from all teams.
-->

# Feature Specification: [FEATURE NAME]

**Feature Branch**: `[###-feature-name]`
**Created**: [DATE]
**Status**: Draft
**Version**: 1.0
**Project**: [Optional - link to project.md if part of a multi-feature project]
**Input**: User description: "$ARGUMENTS"

## Experience Vision *(mandatory)*

<!--
  Write 3-5 sentences describing what success feels like for the customer.
  This is not acceptance criteria or user stories. Describe the ideal
  experience in plain language.

  Use this to judge the work. At sprint review, engineering and Product
  check whether what they built serves this vision.

  Example (gamification feature):
  "A partner rep opens the portal on Monday morning, immediately sees they're
  200 points behind the leaderboard leader, clicks into an activity they can
  complete today, and closes the tab feeling like they have a game to play
  this week."
-->

[Write the experience vision here. What does success feel like for the customer?]

## User Scenarios & Testing *(mandatory)*

<!--
  IMPORTANT: User stories should be PRIORITIZED as user journeys ordered by importance.
  Each user story/journey must be INDEPENDENTLY TESTABLE - meaning if you implement just ONE of them,
  you should still have a viable MVP (Minimum Viable Product) that delivers value.
  
  Assign priorities (P1, P2, P3, etc.) to each story, where P1 is the most critical.
  Think of each story as a standalone slice of functionality that can be:
  - Developed independently
  - Tested independently
  - Deployed independently
  - Demonstrated to users independently
-->

### User Story 1 - [Brief Title] (Priority: P1)

[Describe this user journey in plain language]

**Why this priority**: [Explain the value and why it has this priority level]

**Independent Test**: [Describe how this can be tested independently - e.g., "Can be fully tested by [specific action] and delivers [specific value]"]

**Acceptance Scenarios**:

1. **Given** [initial state], **When** [action], **Then** [expected outcome]
2. **Given** [initial state], **When** [action], **Then** [expected outcome]

---

### User Story 2 - [Brief Title] (Priority: P2)

[Describe this user journey in plain language]

**Why this priority**: [Explain the value and why it has this priority level]

**Independent Test**: [Describe how this can be tested independently]

**Acceptance Scenarios**:

1. **Given** [initial state], **When** [action], **Then** [expected outcome]

---

### User Story 3 - [Brief Title] (Priority: P3)

[Describe this user journey in plain language]

**Why this priority**: [Explain the value and why it has this priority level]

**Independent Test**: [Describe how this can be tested independently]

**Acceptance Scenarios**:

1. **Given** [initial state], **When** [action], **Then** [expected outcome]

---

[Add more user stories as needed, each with an assigned priority]

### Edge Cases

<!--
  ACTION REQUIRED: The content in this section represents placeholders.
  Fill them out with the right edge cases.
-->

- What happens when [boundary condition]?
- How does system handle [error scenario]?

## Requirements *(mandatory)*

<!--
  ACTION REQUIRED: The content in this section represents placeholders.
  Fill them out with the right functional requirements.
-->

### Functional Requirements

- **FR-001**: System MUST [specific capability, e.g., "allow users to create accounts"]
- **FR-002**: System MUST [specific capability, e.g., "validate email addresses"]  
- **FR-003**: Users MUST be able to [key interaction, e.g., "reset their password"]
- **FR-004**: System MUST [data requirement, e.g., "persist user preferences"]
- **FR-005**: System MUST [behavior, e.g., "log all security events"]

*Example of marking unclear requirements:*

- **FR-006**: System MUST authenticate users via [NEEDS CLARIFICATION: auth method not specified - email/password, SSO, OAuth?]
- **FR-007**: System MUST retain user data for [NEEDS CLARIFICATION: retention period not specified]

### Key Entities *(include if feature involves data)*

- **[Entity 1]**: [What it represents, key attributes without implementation]
- **[Entity 2]**: [What it represents, relationships to other entities]

## Non-Goals *(mandatory)*

<!--
  Explicitly list what this feature does NOT include.
  This prevents scope creep and clarifies boundaries.
  Note: Project-level "out of scope" items belong in project.md if this spec is part of a project.
-->

- **NG-001**: This feature does NOT [explicit exclusion, e.g., "support bulk import of data"]
- **NG-002**: This feature does NOT [explicit exclusion, e.g., "include administrative management UI"]
- **NG-003**: This feature does NOT [explicit exclusion, e.g., "integrate with third-party analytics"]

## Existing Implementation / Prior Art *(mandatory)*

<!--
  Name any POC, prototype, or existing code that already covers part of this feature
  (repo, branch, or path, and who built it). Write "None" if there is nothing.
  /speckit.plan reads this and compares that code against this spec: anything the code
  does that this spec does not say gets an explicit Remove / Defer / Add-to-spec decision.
-->

- **Existing code**: [repo/branch/path and owner, or "None"]

## Sign-Off *(advisory)*

<!--
  Track team approvals for this specification.
  Sign-off is advisory and does not block workflow progression.
-->

| Stage | Team | Approver | Date | Status |
|-------|------|----------|------|--------|
| Spec Draft | Product | | | Pending |
| Spec Review | Engineering | | | Pending |
| Spec Review | QA | | | Pending |
| Final Sign-Off | All | | | Pending |

## Success Criteria *(mandatory)*

<!--
  ACTION REQUIRED: Define measurable success criteria.
  These must be technology-agnostic and measurable.
-->

### Measurable Outcomes

- **SC-001**: [Measurable metric, e.g., "Users can complete account creation in under 2 minutes"]
- **SC-002**: [Measurable metric, e.g., "System handles 1000 concurrent users without degradation"]
- **SC-003**: [User satisfaction metric, e.g., "90% of users successfully complete primary task on first attempt"]
- **SC-004**: [Business metric, e.g., "Reduce support tickets related to [X] by 50%"]

## Adoption & Rollout *(mandatory)*

<!--
  How do EXISTING customers move onto this feature? Do not only cover how it
  behaves for new customers who sign up later. Most features affect customers
  who already exist. Decide, on purpose, what happens to them.

  This is a PRODUCT decision (who gets what, when). The TECHNICAL mechanics of any
  breaking change or schema migration live in the plan's Migration Plan, not here.

  Draft your best answer at spec time; /speckit.clarify will refine it with the
  team. If this changes existing behaviour, /speckit.plan measures the real
  cohort in production (read-only) and flags it if the numbers differ from yours. If the feature does not affect any existing customers
  (net-new product with no current users, internal refactor, doc-only change),
  replace the bullets with the single line:
  "No existing-customer impact — <reason>." and omit the rest.
-->

- **Existing cohort**: [Who already exists that this touches — accounts/tenants/users, and rough scale]
- **Adoption path**: [Automatic for all existing X / opt-in via <setting> / grandfathered on old behaviour]
- **One-time migration**: [Backfill of existing data/config needed — or none]
- **Transition & comms**: [Deprecation window, in-app announcement, enablement doc — or none]

## Observability & Telemetry *(optional — added by /speckit.clarify when there is feature-specific telemetry to pin down)*

<!--
  HOW THIS SECTION WORKS

  - Project-wide observability conventions (event naming style, required structured
    log fields, PII redaction policy, dashboard standards) live in the Engineering Charter,
    NOT here. /speckit.charter captures them once for the initiative.
  - This section captures only what is *new for this feature*: specific events to
    emit, feature-specific fields, an audit trail need, a dashboard row, etc.
  - /speckit.clarify will propose feature-specific items derived from the spec for
    the team to react to. If there is nothing feature-specific worth capturing
    (e.g. internal refactor, copy change), this section is omitted entirely with
    a one-line note in the Clarifications section.
  - SLOs and alert thresholds are NOT captured here — those are owned by the
    regression process.

  Subsections are added by /speckit.clarify on demand from this set:
  Product Analytics Events / Structured Log Fields / Metrics / Traces /
  Audit Trail / Dashboards. Only include the subsections that apply.
-->

[This section is empty until /speckit.clarify populates it with feature-specific telemetry, or confirms none is needed.]

## Changelog

<!--
  Track significant changes to this specification.
  This spec is a LIVE DOCUMENT - update it as requirements evolve.
-->

| Version | Date | Author | Change Description |
|---------|------|--------|-------------------|
| 1.0 | [DATE] | [Author] | Initial draft |
