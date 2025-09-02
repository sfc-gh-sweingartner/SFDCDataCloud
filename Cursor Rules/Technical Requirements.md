### Cursor Rules — Technical Requirements: Telco Autonomous Network Demo

#### Environments & Regions
- Salesforce Developer Edition with Data Cloud: ca-central-1.
- Snowflake: start with trial account (no IP restrictions) for initial phases; optionally test SE demo environment (ca-central-1) later.
- Braze: environment exists but not co-located; cross-region acceptable for demo with small volumes.

---

#### Connectivity & Integration
- Salesforce → Snowflake (Data Out):
  - Target: Salesforce Data Cloud zero-copy live sharing to Snowflake. Configure share and consume as views/tables without ETL.
  - Gating check: Validate the first zero-copy connection early before deeper work.
  - Prerequisite in this project: Complete Data Cloud `Setup Assistant` and then configure `Setup → External Integrations → Snowflake` using the Snowflake service account (`YOURNAME_PYTHON`) and RSA key. Provisioning can take ~30–60 minutes before "New" actions appear in Data Streams / Data Share Targets.
- Snowflake → Salesforce (Data In):
  - Primary approach: Snowflake External Function to Salesforce REST APIs (immediate business value delivery).
  - Secondary approach: Data Cloud federation of Snowflake views mapped to DMO/activation into Sales/Service Cloud (technical validation).
  - Implementation order: External Function in Phase 1, federation testing in Phase 1-2 for comparison.
  - Reference: Pros/cons analysis available in /Users/sweingartner/Cursor/SFDCDatacloud/Reference/Snow2SFDCOptions.md 
- Braze ↔ Snowflake:
  - Outbound: Cloud Data Ingestion (CDI) for attributes/segments from Snowflake to Braze.
  - Inbound: Secure Data Sharing or supported connector to land engagement metrics back in Snowflake.

Network & security prerequisites
- Start with Snowflake trial account (no IP restrictions) to ensure outbound connectivity to Salesforce/Braze domains.
- Test SE demo account later once foundation is proven on trial account.
- OAuth token provider per Salesforce Data Cloud OpenFlow guidance for secure auth.
- Secrets management for External Functions: use Snowflake secrets/credentials and network rules.

---

#### Data & Identity

**Data Volumes (Salesforce Data Cloud Developer Limits Compliant)**
- Target: 10,000 synthetic customers (Accounts/Contacts), 30,000 support tickets (Cases).
- Demo capability: Generate hundreds of additional tickets during demo scenarios.
- Constraint awareness: Stay well within 100GB total data, 300 DMOs, 100 data streams limits.

**Data Objects & Sources**
- Salesforce objects: Accounts, Contacts, Cases (seeded via APIs).
- Data Cloud: DLO/DMO exposed via zero-copy; optional Identity Resolution to produce a stable unified person identifier.
- Snowflake ODS (subset for demo): align with `Reference/ods_poc_design_temp.md` minimal slice — raw staging tables for telemetry, transforms to small feature tables (e.g., affected status, ETA), and a join layer to Salesforce-unified profiles.

**Identity Resolution Strategy**
- Person-level joins allowed (synthetic PII). Keep consistent synthetic keys across datasets.
- Primary join key: CUSTOMER_ID (consistent across all systems).
- Secondary keys: Phone number, email address, account number.
- Ensure identity schema is shared across ODS and Braze projects for end-to-end consistency.

---

#### Processing & Compute
- There is a technical dependency on the ODS Cursor demo project.  Inform me when I should pause this build and I will complete the build of that ODS project
- That project will ingest (network demo slice): Snowpipe Streaming or simple staged loads for telemetry/faults.
- That project will transforms: Streams/Tasks (or Dynamic Tables if needed for simplicity) to derive affected customers and ETA.
- Warehouses:
  - Transform WH: sized S–M for small demo volumes.
  - Interactive WH: XS–S for queries and demos; multi-cluster optional.
- Performance aim: responsive demo; no strict SLAs.

---

#### Application Layer
- Salesforce UI: Sales/Service Cloud record views show Snowflake-derived attributes via Data Cloud mapping/federation.
- Snowflake: Snowsight for queries/visuals; later, Streamlit in Snowflake for consolidated demo views and/or simulated remediation trigger.
- Braze: Canvas/journeys triggered by Snowflake-fed segments; check at least one channel (push/SMS/email) per availability.
- Snowflake Intelligence: showcased in Phase 4 for NLQ insights over unified data.

---

#### Security & Governance (demo-appropriate)
- Synthetic PII only; minimal masking/row policies (optional) since this demo focuses on Salesforce integration.
- RBAC: least privilege roles for demo users in Snowflake.
- Logging/observability: use QUERY_TAGs and ACCOUNT_USAGE to measure key steps.

---

#### Tooling & Versions
- Python 3.11 for any orchestration/utilities.
- If running in Snowflake (e.g., Streamlit), restrict to packages available in the Snowflake Anaconda channel.
- APIs: Salesforce REST APIs for seeding data; Snowflake SQL for orchestration; Braze CDI configurations.

---

#### Gating Checks & Fallbacks
- G0: Phase 0 - Basic zero-copy connection validation on trial account (must-pass gate).
- G1: Establish full zero-copy connection from Data Cloud to Snowflake with demo volumes (must-pass, otherwise stop per stakeholder preference).
- G2: Verify Snowflake can surface computed attributes back into Salesforce via External Function (primary), and test federation (secondary).
- G3: Trial account proven; optionally migrate to SE demo environment for final phases.

---

#### Risks (technical) & Mitigations
- Zero-copy unavailable in Developer Edition → stop; communicate decision.
- IP allowlists prevent required calls → use trial Snowflake or request allowlist updates. 
- Identity resolution challenges at person-level → pre-generate consistent synthetic IDs; document mapping.
- Braze region mismatch → keep volumes tiny; accept increased latency; simulate with an API or live share;  document as demo constraint.


