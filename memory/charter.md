# [PROJECT_NAME] Engineering Charter
<!-- The Engineering Charter records the main architectural decisions and implementation
     principles for this initiative. These decisions drive how /speckit.plan structures the
     implementation and how /speckit.implement executes it.
     The agent file covers product truths that apply everywhere; this charter covers
     engineering guidance specific to this initiative. Write concrete, actionable decisions
     that constrain later technical choices. Do not write abstract best practices.

     TESTING IS NOT A CHARTER CONCERN. Strict TDD is a pipeline invariant enforced by
     /speckit.tasks and /speckit.implement (test tasks ordered first; red-green-refactor),
     independent of this charter. Do NOT add a testing principle here or turn testing into
     a charter Q&A. The only exception, spikes, is an execution-time flag
     (/speckit.tasks --spike), not a charter choice. -->

## Core Architectural Decisions

### [PRINCIPLE_1_NAME]
<!-- Example: I. Library-First Architecture -->
[PRINCIPLE_1_DESCRIPTION]
<!-- Example: Every feature starts as a standalone library with CLI interface; Libraries must be self-contained, independently testable, documented; This decision shapes how /speckit.plan structures phases and module boundaries -->

### [PRINCIPLE_2_NAME]
<!-- Example: II. Text-Based Interfaces -->
[PRINCIPLE_2_DESCRIPTION]
<!-- Example: Every library exposes functionality via CLI; Text in/out protocol: stdin/args → stdout, errors → stderr; Support JSON + human-readable formats; This ensures observability and testability across all components -->

### [PRINCIPLE_3_NAME]
<!-- Example: III. Code Quality & Standards -->
[PRINCIPLE_3_DESCRIPTION]
<!-- Example: Lint + format gates enforced in CI; type checking required; no merge on failing quality gates -->

### [PRINCIPLE_4_NAME]
<!-- Example (OPTIONAL — include only if the initiative has a user-facing surface; omit for API/backend/infra work): IV. UX & Design Inputs -->
[PRINCIPLE_4_DESCRIPTION]
<!-- Example: Internal component library is the source of truth for UI; design assets handed off via Figma (link recorded in the spec) — Figma is optional, not mandatory; accessibility held to WCAG 2.1 AA; responsive breakpoints defined in design tokens -->

### [PRINCIPLE_5_NAME]
<!-- Example: V. Simplicity Constraints / VI. Versioning Strategy / VII. Observability & Telemetry Conventions -->
[PRINCIPLE_5_DESCRIPTION]
<!--
  Example (Simplicity): Maximum 3 projects for initial implementation
  Example (Versioning): MAJOR.MINOR.BUILD with semantic-release
  Example (Observability & Telemetry — capture project-wide conventions here so feature
  specs only carry feature-specific instances):
    - Logging: structured JSON via <library>; every log line includes tenant_id, user_id,
      request_id, feature=<feature_name>; ERROR pages oncall, WARN does not.
    - PII: <list of fields> redacted at the logger before emission; never logged in plain text.
    - Tracing: OpenTelemetry, span name pattern `<feature>.<operation>`, parent inherited
      from inbound HTTP trace.
    - Metrics: Prometheus-style; counters as `<feature>_<action>_total`, histograms as
      `<feature>_<operation>_ms`.
    - Product analytics: Segment → Amplitude; event names follow `Object Verbed` convention.
    - Dashboards: new features extend existing per-team Grafana board unless their domain
      warrants a new one.
    - SLOs and alert thresholds: managed in the regression process, not in feature specs.
-->

## [SECTION_2_NAME]
<!-- Example: Technical Constraints, Security Architecture, Migration Strategy, etc. -->

[SECTION_2_CONTENT]
<!-- Example: "All persistent storage uses PostgreSQL with Alembic migrations",
     "Auth via OAuth2 with JWT tokens", "All user-facing strings externalised for AI translation",
     "Breaking changes require migration plan with rollback strategy" -->
<!-- Example (Changing existing behaviour — read by /speckit.plan steps 4d and 4e):
       - CONFIG_CENSUS: <private repo or folder> of CSV files per region, refreshed daily;
         read its README first; customer ids and names may appear in plans and tickets.
       - PROD_READ_ROUTE: SQL through <reporting tool>, US and EU separately;
         saved queries for forms, fields, flags and features by customer live in <place>.
       - LOG_ONLY_PREFIX: `LOG_ONLY_REJECT <check-name>`; ENFORCED_PREFIX: `ENFORCED_REJECT
         <check-name>`. ERROR level, customer id and request or trace id, field names only
         (never values users typed). If ERROR pages on call, exclude both prefixes from paging.
       - LOG_COUNT_METHOD: CloudWatch metric filter on the prefix, per region.
       - LOG_ONLY_DURATION: at least one release; low-traffic checks wait for <N> requests.
       - FLAG_TURN_ON_OWNER: the reviewer confirms no wrong rejections on the follow-up
         ticket; the tech lead turns the flag on (with Product when customers will notice).
       - FAST_TRACK_TIMING: normal release; a named watcher checks the alert on the first
         working morning in each region. Alert thresholds come from the regression process. -->

## [SECTION_3_NAME]
<!-- Example: Development Workflow, Quality Gates, Deployment Architecture, etc. -->

[SECTION_3_CONTENT]
<!-- Example: "CI pipeline: lint → test → build → deploy to staging",
     "All PRs require contract test pass before merge",
     "Feature flags for all user-facing changes" -->

## Governance
<!-- How these architectural decisions evolve. The charter supersedes all other practices.
     Amendments require documentation, approval, and downstream impact assessment. -->

[GOVERNANCE_RULES]
<!-- Example: All PRs/reviews must verify compliance with architectural decisions;
     Complexity beyond these decisions must be justified in plan.md;
     Use [GUIDANCE_FILE] for runtime development guidance -->

<!--
## Derivation Log (auto-generated by /speckit.charter Q&A)
Records how each architectural decision was derived. Do not edit manually.
### Session YYYY-MM-DD
- Category: [category] → Decision: [name] (Source: Detected/Q&A/User-authored)
-->

**Version**: [CHARTER_VERSION] | **Ratified**: [RATIFICATION_DATE] | **Last Amended**: [LAST_AMENDED_DATE]
<!-- Example: Version: 2.1.1 | Ratified: 2025-06-13 | Last Amended: 2025-07-16 -->
