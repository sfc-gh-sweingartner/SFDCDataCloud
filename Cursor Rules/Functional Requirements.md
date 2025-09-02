### Cursor Rules — Functional Requirements: Telco Autonomous Network Demo (Salesforce ↔ Snowflake ↔ Braze)

#### Purpose
Define a phased, demo-first functional design that showcases Snowflake’s role in enabling a Telco's autonomous network vision, centered on zero-copy live sharing with Salesforce Data Cloud and closed-loop activation with Braze. This document captures scope, use cases, acceptance criteria, and decision points so Cursor can align all work.

### Approach
- There are three related Cursor demo projects.   1) An autonomous network ODS PoC   2) A Braze + Snowflake integration demo and 3) This Salesforce + Snowflake demo that will also leverage the other two projects so that they could be integrated in the future
- We will do a first run through the project with a focus on rapidly delivering the technical framework that it hangs together.  THen I can rerun through the project a secnod time to enhance the data and develop more impactful demos.   There is uncertainty whether the Salesforce developer account with data cloud will enable live shares into the Snowflake account.  So, that is the main concern to quickly determine.  

---

#### Objectives
- Prove live, no-copy access of Salesforce Data Cloud data in Snowflake.
- Show Snowflake-derived insights flowing back to Salesforce for agent context.
- Demonstrate a network fault narrative from detection to proactive customer outreach (primary).
- Close the loop by activating segments in Braze and observing engagement in Snowflake (later phase).
- Illustrate steps toward Level 4 autonomous behavior (conditional automated actions with guardrails).

---

#### Phasing Overview
- Phase 0: Validate environments can connect
- Phase 1: Salesforce ↔ Snowflake zero-copy foundation (minimal happy path).
- Phase 2: Network ODS mini-slice joined to customer records; Salesforce awareness.
- Phase 3: Braze activation loop; engagement closes back into Snowflake.
- Phase 4: “Autonomous network” storyline incl. simple ML/Intelligence and simulated remediation.
- Phase 5: Revisit high impact business outcomes in particular supporting level 4 and level 5 intent driven autonomous networks and also customer retention.  Enhance the data, code, and front ends of the demo accordingly.  

Notes from stakeholder answers:
- Salesforce Dev org with Data Cloud in ca-central-1; Snowflake environment to be in ca-central-1.
- Zero-copy is mandatory for proceeding; if it fails, project likely stops rather than using CRMA.
- Primary scenario: Network fault → proactive communications; additional use cases planned later.
- Customer-level granularity is in scope (synthetic PII acceptable for demo).
- Braze exists but not in same region; address later.
- Claim contribution to Level 4 autonomy for part of the flow.
- No strict SLAs; optimize for perceived speed; expect natural latencies across systems.
- Network/IP allowlists exist in SE demo env; a trial Snowflake without restrictions is an option.

---

#### Primary Use Case (Phase 2–4 storyline)
- Network fault occurs (synthetic). Snowflake ODS derives affected customers and ETA.
- Salesforce agent view reflects impacted status for those customers.
- Braze sends proactive messages; engagement returns to Snowflake for analysis.
- Optional: Simple auto-remediation trigger is simulated from Snowflake with guardrails.

Secondary backlog use cases
- Churn prevention: churn band from Snowflake drives retention journey in Braze.
- Upsell/cross-sell: next-best-offer segment activation.
- Consent-first activation: Snowflake as single source of consent pushed to Braze.

---

#### Functional Requirements per Phase

Phase 1 — Zero-copy foundation
- Create Accounts/Contacts/Cases via Salesforce APIs to seed data.
- Configure Data Cloud to unify and expose designated objects via zero-copy to Snowflake.
- Query Salesforce data from Snowflake without ETL.
- Compute a simple Snowflake-derived attribute (e.g., vip_flag or churn_risk_band) and make it visible on a Salesforce record (via Data Cloud federation or later mechanism).

Phase 2 — Network ODS mini-slice
- Project Approach: Review separate ODS demo project.  Assume that project will be built (e.g. simulated kafka stream, transform, feature engineering) and leverage those assets that exist in the same database in this PoC.  State the handoff (e.g. table design, snowflake streams and tasks, UDF action)
- Direct the other project to run an automated ingestion of synthetic network telemetry/faults to Snowflake ODS tables.
- Join to salesforce / service cloud data to :  
 - Derive impacted customers at person level (granular joins allowed; synthetic PII).
 - Surface “affected_by_outage + eta” back on Salesforce records for agent awareness.

Phase 3 — Braze activation loop
- From Snowflake, push attributes/segments (affected_by_outage, churn_risk_band, next_best_offer) to Braze.
- Receive engagement (opens/clicks/conversions) back into Snowflake for analysis.
- Project Approach: As Braze is in a different region, we will assume a different demo project will connect Braze to Snowflake in a different region.  Then we will simulate the behaviour or send data to the other Snowflake account to simulate that it's in the same Snowflake environment

Phase 4 — Toward Level 4 autonomy
- Add a simple ML/Complete classification and recommended action.
- Trigger a simulated remediation under guardrails; document conditions.
- Showcase Snowflake Intelligence for NLQ insights over unified data.

Phase 5 — Enhance the demo for highest business impact
- Revisit potential high impact business outcomes in particular supporting level 4 and level 5 intent driven autonomous networks and also customer retention.  
- Enhance the data, code, and front ends of the demo accordingly.  

Out of scope for initial demo
- Production-grade governance hardening; advanced DR; real network integrations.

---

#### Demo UX Flows (high-level)
- P1: Create/modify a Case in Salesforce → show it available in Snowflake via zero-copy → compute a flag → view the flag in Salesforce.
- P2: Trigger a synthetic fault → show impacted customers in Snowflake → view affected status on those customers in Salesforce.
- P3: Show Braze journey auto-triggering from Snowflake-fed segment → verify engagement flows back to Snowflake.
- P4: Ask a question in Snowflake Intelligence about the event and show a simulated remediation trigger from Snowflake.
- P5: TBD.  Probably the same technical framework except improved value of the demos

---

#### Detailed Demo Script & User Experience

**Phase 0 Demo (Zero-Copy Validation)**
- Audience: Technical stakeholders, proof of concept
- Duration: 5-10 minutes
- Script:
  1. Show Salesforce org with 10-20 sample customer records
  2. Navigate to Data Cloud and show zero-copy share configuration
  3. Switch to Snowflake and show shared data appearing as tables
  4. Execute simple query: `SELECT * FROM SALESFORCE_ACCOUNTS LIMIT 10`
  5. Demonstrate: "No ETL, no data movement, live access to Salesforce data"

**Phase 1 Demo (Foundation with External Function)**
- Audience: Business + technical stakeholders
- Duration: 15-20 minutes
- Setup: 10,000 customers, 30,000 support tickets pre-loaded
- Script:
  1. **Salesforce Context** (3 mins):
     - Show customer record for "Sarah Johnson" with recent service issues
     - Navigate through related support cases and account details
     - Highlight: "This is our current view, but we're missing broader context"
  
  2. **Snowflake Enrichment** (5 mins):
     - Switch to Snowflake, show same customer data live from Salesforce
     - Run analysis: "Which customers have multiple recent cases?"
     - Compute churn risk score using ML model: `CALL COMPUTE_CHURN_RISK('CUST_12345')`
     - Show result: "Sarah has 85% churn risk due to recurring network issues"
  
  3. **Intelligent Action** (5 mins):
     - Trigger External Function to update Sarah's record in Salesforce
     - Show function call: `SELECT UPDATE_SALESFORCE_CUSTOMER('CUST_12345', 'churn_risk_high', 'network_issues')`
     - Return to Salesforce → Show churn risk flag now visible on Sarah's record
     - Demonstrate: "Agent now has AI-driven insights from unified data"
  
  4. **Business Impact** (2 mins):
     - Show before/after view of customer record
     - Explain: "Real-time AI insights without data movement or Einstein costs"

**Phase 2 Demo (Network Integration)**
- Audience: Network operations + customer service teams
- Duration: 20-25 minutes
- Script:
  1. **Network Event Simulation** (5 mins):
     - Show Snowflake dashboard with live network telemetry
     - Trigger synthetic network outage: "Cell tower CB_SYD_001 experiencing issues"
     - Show affected area on map visualization
  
  2. **Customer Impact Analysis** (8 mins):
     - Run query to identify affected customers: "Who's impacted by this outage?"
     - Show results: "47 customers affected, including 8 VIP customers"
     - Correlate with existing support tickets: "12 customers already complained today"
     - Compute proactive communication priority: "Send immediate alerts to VIP, general updates to others"
  
  3. **Salesforce Agent Experience** (7 mins):
     - Switch to Salesforce Service Console
     - Show Sarah Johnson's record now displaying: "Customer affected by ongoing network outage CB_SYD_001, ETA: 2 hours"
     - Demonstrate agent workflow: "Agent can see network context before customer calls"
     - Create new case linked to network incident: Auto-populated with incident details
  
  4. **Operational Excellence** (5 mins):
     - Show metrics dashboard: "Response time improved by 60%, customer satisfaction up 25%"
     - Demonstrate autonomous workflow: "From fault detection to customer awareness in under 60 seconds"

**Phase 3 Demo (Braze Marketing Activation)**
- Audience: Marketing team + customer experience leads
- Duration: 15-20 minutes
- Script:
  1. **Proactive Customer Communications** (8 mins):
     - Show affected customers being pushed to Braze in real-time
     - Demonstrate personalized messages: VIP customers get SMS with compensation offer
     - Show message content: "Hi Sarah, we're aware of the service issue in your area. As an apology, enjoy 5GB bonus data this month."
     - Track message delivery and engagement rates
  
  2. **Closed-Loop Analysis** (7 mins):
     - Show Braze engagement data flowing back to Snowflake
     - Analyze results: "85% message open rate, 60% offer redemption"
     - Correlate with support call volume: "30% reduction in calls about this outage"
     - Update customer satisfaction scores based on proactive communication

**Phase 4 Demo (AI-Powered Insights & Automation)**
- Audience: C-level executives, strategic decision makers
- Duration: 25-30 minutes
- Script:
  1. **Natural Language Intelligence** (10 mins):
     - Open Snowflake Intelligence interface
     - Ask: "What network issues caused the most customer complaints this month?"
     - Show AI analysis: "Cell tower congestion in Sydney CBD caused 23% of complaints, affecting primarily business customers during peak hours"
     - Follow-up question: "What's the ROI of our proactive communication program?"
     - AI response: "Proactive communications reduced support calls by 35%, saving $1.2M annually in call center costs"
  
  2. **Autonomous Network Actions** (10 mins):
     - Show ML model detecting pattern: "Congestion predicted at CB_MEL_005 in next 30 minutes"
     - Trigger automated remediation: Traffic rerouting algorithm activated
     - Show Cortex Complete analyzing logs: "Root cause identified: Sporting event causing 300% traffic spike"
     - Demonstrate Level 4 autonomy: "System automatically adjusts without human intervention"
  
  3. **Strategic Business Impact** (5 mins):
     - Show executive dashboard with key metrics:
       - Customer churn reduced by 23% through predictive interventions
       - Network efficiency improved by 18% through autonomous optimization
       - Customer satisfaction scores up 31% due to proactive communications
     - ROI calculation: "$12M annual value from unified data and AI insights"

**Phase 5 Demo (Future Vision - Level 5 Autonomous Network)**
- Audience: Strategic customers, innovation leaders
- Duration: 10-15 minutes
- Script:
  1. **Predictive Customer Journey** (5 mins):
     - Show ML models predicting customer behavior 30 days ahead
     - Demonstrate: "Sarah will likely upgrade to 5G plan next month based on usage patterns"
     - Show pre-emptive personalized offers and communications
  
  2. **Self-Healing Network Ecosystem** (5 mins):
     - Simulate complex multi-site network event
     - Show autonomous healing: Traffic rerouting, capacity adjustment, customer communication
     - Demonstrate: "Network heals itself while keeping customers informed"
  
  3. **Business Transformation** (5 mins):
     - Show transformation metrics: "From reactive support to predictive customer success"
     - ROI summary: "67% reduction in operational costs, 45% increase in customer lifetime value"
     - Future roadmap: "This is just the beginning of your autonomous network journey"

**Cross-Phase Transitions**
- Each demo phase builds on the previous
- Can be run as integrated 60-90 minute experience or separate focused sessions
- Data and scenarios carry forward to show continuous improvement
- Always end with clear business value and ROI metrics

---

#### Acceptance Criteria (Definition of Done)
- Phase 1 DoD:
  - Zero-copy objects visible in Snowflake; queries run without ETL/movement.
  - A Snowflake-derived attribute is visible on a Salesforce record shortly after computation.
- Phase 2 DoD:
  - Synthetic network event sets “affected_by_outage + eta” on identified customers; visibility in Salesforce confirmed.
- Phase 3 DoD:
  - Braze journey triggers from Snowflake-fed segments; at least one engagement metric lands back in Snowflake.
- Phase 4 DoD:
  - Simulated remediation triggers under documented conditions; Snowflake Intelligence showcased.
- Phase 5 DoD:
  - Able to illustrate value that will save or make the customer tens of millions of dollars of profit per year

---

#### Non-Functional Goals
- Latency: no hard SLOs; aim for a snappy demo experience. Acknowledge external system lag.
- Accuracy: joins at person-level for demo; identity approach documented in technical doc.
- Security: synthetic PII; minimal governance for this demo; network/IP constraints considered.
- Operability: simple toggles to replay scenarios reliably in rehearsals.

---

#### Data Scope & Identity

**Data Volumes (Salesforce Data Cloud Developer Limits Compliant)**
- Target: 10,000 synthetic customers (Accounts/Contacts), 30,000 support tickets (Cases)
- Demo capability: Generate hundreds of additional tickets during demo scenarios
- Constraint awareness: Stay well within 100GB total data, 300 DMOs, 100 data streams limits

**Identity & Geography**
- Person-level granularity using synthetic identities; identity resolution approach defined in "Identity and Data Model Design.md"
- Geographies: Australian contexts for network and customer data (Sydney, Melbourne, Brisbane focus)
- Join keys: CUSTOMER_ID (primary), phone number, email address, account number
- Data / api / designs align with the other two projects per shared identity design document 

---

#### Options & Decision Log (functional)
- Data Cloud zero-copy is required to continue — decision: Proceed only if it works in Dev org.
- Primary scenario — decision: Network fault → proactive comms.
- Snowflake → Salesforce return path — status: Open (federation vs direct API write) to decide later.
- Person-level joins — decision: Allowed (synthetic PII acceptable).
- Braze region mismatch — status: Open mitigation later.
- Intelligence showcase — decision: Phase 4.
- Connectivity/IP allowlists — risk acknowledged; trial account fallback available.

---

#### Dependencies
- Salesforce Dev Edition with Data Cloud (ca-central-1).
- Snowflake account in ca-central-1 (or trial without IP restrictions for setup).
- Braze workspace (channels TBD; may operate cross-region for demo).

---

#### Risks (functional)
- Zero-copy unavailable in Dev org → project halts (explicit stakeholder preference).
- Network/IP constraints impede federation → use trial Snowflake for configuration steps.
- Identity linkage complexity at person-level → reserve time to seed consistent synthetic keys.


