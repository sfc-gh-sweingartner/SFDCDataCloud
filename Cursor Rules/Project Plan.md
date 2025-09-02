### Cursor Rules — Project Plan: Telco Autonomous Network Demo

#### Milestones
- M0: [This phase is complete] Readiness — confirm orgs, regions, and access (Salesforce Dev with Data Cloud in ca-central-1; Snowflake trial account; Braze workspace access).
- M0.5: [This phase is complete] Phase 0 validation — zero-copy connectivity test (must-pass gate).
- M1: [This phase is complete] Zero-copy connection established with sample data.
- M2: Salesforce record visible in Snowflake; Snowflake-derived attribute visible back in Salesforce via External Function.
- M3: Network ODS mini-slice live; impacted customers flagged; visibility in Salesforce.
- M4: Braze activation live; engagement returns to Snowflake.
- M5: Level 4 storyline rehearsal — Intelligence + simulated remediation.
- M6: End to end solution enhanced to show high value demos 

---

#### Phased Work Breakdown

Phase 0 [This phase is complete] — Zero-copy validation (critical gating test)
- Set up Salesforce Developer Edition with Data Cloud in ca-central-1.
- Set up Snowflake trial account (no IP restrictions).
- Create minimal test data in Salesforce (10-20 Accounts/Contacts).
- Configure basic Data Cloud zero-copy share to Snowflake.
- Validate that Salesforce data appears in Snowflake without ETL.
- Duration: 1-2 days (must-pass gate before proceeding).

Phase 1 — Zero-copy foundation (fast validation)
- Create Salesforce API seeders to generate 10,000 customers and 30,000 support tickets.
- Configure Data Cloud unification and zero-copy share to Snowflake.
- Validate Snowflake queries over zero-copy objects.
- Compute a simple attribute in Snowflake and surface it back in Salesforce via External Function (primary method).
- Test Data Cloud federation as secondary method for technical validation.

Phase 2 — Network ODS mini-slice
- Create small synthetic telemetry/fault generator and land events in Snowflake.
- Derive affected customers and ETA; join to Salesforce-unified profiles.
- Expose affected status back to Salesforce for agent visibility.

Phase 3 — Braze activation loop
- Define attributes/segments (affected_by_outage, churn_risk_band, next_best_offer).
- Configure Braze CDI from Snowflake; trigger a journey; verify one channel end-to-end.
- Land engagement back in Snowflake for analysis.

Phase 4 — Toward Level 4 autonomy
- Add simple ML/Complete classification and recommended action in Snowflake.
- Implement a simulated remediation trigger (guardrail rules documented).
- Showcase Snowflake Intelligence over unified data.

---

#### Deliverables
- Functional and technical rule docs (this set) kept current.
- Config checklists: Data Cloud ↔ Snowflake zero-copy, Braze CDI.
- Demo data seeders and scenario toggles (scripts/configs).
- Demo runbook with step-by-step flows and expected outcomes per phase.

---

#### Dependencies & Access
- Salesforce Dev Edition (Data Cloud enabled) with API access.
- Snowflake trial account (no IP restrictions) with ability to accept Data Cloud share.
- Optional: Snowflake SE demo environment (ca-central-1) for later testing.
- Braze workspace with at least one messaging channel configured.
- Network allowances: outbound from Snowflake to Salesforce/Braze domains if needed.

---

#### Timeline (indicative, flexible)
- P0: 1–2 days (zero-copy validation — must-pass gate).
- P1: 1–2 days (foundation with external function).
- P2: 2–4 days.
- P3: 2–3 days (depends on Braze readiness).
- P4: 2–3 days.
- P5: 2-3 days.

---

#### Risks & Mitigations
- Zero-copy not available → stop per stakeholder preference; document outcome.
- IP allowlists block setup → use Snowflake trial or request allowlist updates.
- Person-level identity mapping complexity → pre-generate consistent synthetic IDs; document mapping.
- Braze region mismatch → low-volume demo only; accept higher latency; document constraint.

---

#### Decision Log (project-level)
- Regions: Salesforce/Data Cloud ca-central-1; Snowflake trial account (no restrictions).
- Primary narrative: Network fault → proactive comms.
- Return path method: External Function (primary), Data Cloud federation (secondary validation).
- Intelligence showcase: Phase 4.
- Data volumes: 10,000 customers, 30,000 support tickets, demo generation of hundreds more.
- Connectivity: Start with Snowflake trial, test SE demo environment later.


