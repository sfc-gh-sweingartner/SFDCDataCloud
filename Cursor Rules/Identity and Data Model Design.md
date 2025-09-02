### Cursor Rules — Identity & Data Model Design: Cross-Project Integration Schema

#### Purpose
Define a unified identity resolution and data model strategy that enables seamless integration across three telco demo projects:
1. **Salesforce ↔ Snowflake Demo** (this project)
2. **Network ODS Demo** (separate Cursor project)
3. **Braze ↔ Snowflake Demo** (separate Cursor project)

This document ensures consistent synthetic data generation and identity linkage across all projects to enable end-to-end demonstration scenarios.

---

#### Core Identity Schema

**Primary Customer Identifier**
- `CUSTOMER_ID`: UUID format, consistent across all systems
- Example: `CUST_550e8400-e29b-41d4-a716-446655440000`
- Usage: Primary join key for customer-level data across Salesforce, Snowflake ODS, and Braze

**Secondary Identifiers**
- `PHONE_NUMBER`: Australian mobile format (+61 4XX XXX XXX)
- `EMAIL_ADDRESS`: Synthetic emails (firstname.lastname@example.com)
- `ACCOUNT_NUMBER`: telco-style account format (ACC_XXXXXXXXXX)
- `IMSI`: International Mobile Subscriber Identity for network data (15 digits)
- `DEVICE_ID`: For mobile app tracking and Braze integration

---

#### Salesforce Objects Schema

**Account (B2C Customers)**
```
ACCOUNT_ID (Salesforce ID)
CUSTOMER_ID (External ID - primary cross-system key)
ACCOUNT_NUMBER (unique)
FIRST_NAME
LAST_NAME
PHONE_NUMBER
EMAIL_ADDRESS
BILLING_ADDRESS
SERVICE_ADDRESS
CUSTOMER_SEGMENT (VIP, Standard, Basic)
CURRENT_PLAN
MONTHLY_SPEND
ACCOUNT_STATUS (Active, Suspended, Churned)
CHURN_RISK_SCORE (calculated field)
```

**Contact (Linked to Account)**
```
CONTACT_ID (Salesforce ID)
CUSTOMER_ID (matches Account)
PHONE_NUMBER (primary contact)
EMAIL_ADDRESS (primary contact)
IMSI (for network correlation)
DEVICE_ID (for app/Braze correlation)
PREFERRED_COMMUNICATION_CHANNEL
OPT_IN_MARKETING
OPT_IN_SMS
OPT_IN_EMAIL
```

**Case (Support Tickets)**
```
CASE_ID (Salesforce ID)
CUSTOMER_ID (foreign key)
CASE_NUMBER (auto-generated)
SUBJECT
DESCRIPTION
STATUS (New, In Progress, Resolved, Closed)
PRIORITY (Low, Medium, High, Critical)
CASE_TYPE (Network Issue, Billing, Technical Support, Complaint)
CREATED_DATE
RESOLVED_DATE
NETWORK_INCIDENT_ID (for ODS correlation)
AFFECTED_SERVICE
```

---

#### Network ODS Schema (Correlation Points)

**Customer Network Profile**
```
CUSTOMER_ID (primary key, matches Salesforce)
IMSI (matches Contact)
PHONE_NUMBER (matches Contact)
HOME_CELL_TOWER_ID
SERVICE_PLAN_TYPE
NETWORK_USAGE_PROFILE
LAST_KNOWN_LOCATION
DEVICE_TYPE
```

**Network Incidents**
```
NETWORK_INCIDENT_ID (primary key)
INCIDENT_TYPE (Outage, Degradation, Maintenance)
AFFECTED_CELL_TOWERS (array)
AFFECTED_CUSTOMERS (array of CUSTOMER_IDs)
START_TIME
ESTIMATED_RESOLUTION_TIME
ACTUAL_RESOLUTION_TIME
SEVERITY_LEVEL
INCIDENT_STATUS
```

**Customer Impact Events**
```
EVENT_ID
CUSTOMER_ID (foreign key)
NETWORK_INCIDENT_ID (foreign key)
IMPACT_TYPE (Service Down, Slow Speed, Intermittent)
IMPACT_START_TIME
IMPACT_END_TIME
SERVICE_AFFECTED
COMPENSATION_OFFERED
```

---

#### Braze Integration Schema

**User Attributes (Synced from Snowflake)**
```
CUSTOMER_ID (external_id in Braze)
PHONE_NUMBER
EMAIL_ADDRESS
FIRST_NAME
LAST_NAME
CUSTOMER_SEGMENT
CURRENT_PLAN
MONTHLY_SPEND
CHURN_RISK_SCORE
LAST_NETWORK_ISSUE_DATE
RECENT_CASE_COUNT
PREFERRED_COMMUNICATION_CHANNEL
MARKETING_CONSENT_STATUS
```

**Custom Events (Triggered from Snowflake)**
```
NETWORK_INCIDENT_IMPACT
- customer_id
- incident_id
- impact_severity
- estimated_resolution

CHURN_RISK_ALERT
- customer_id
- risk_score
- risk_factors
- recommended_action

SUPPORT_CASE_CREATED
- customer_id
- case_id
- case_type
- priority
```

---

#### Synthetic Data Generation Strategy

**Volume Targets**
- 10,000 customers (Accounts/Contacts)
- 30,000 support cases (historical)
- 100+ network incidents (for demo scenarios)
- Demo capability: Generate 100-500 new cases during live demo

**Data Distribution Guidelines**
- Customer Segments: 10% VIP, 60% Standard, 30% Basic
- Geographic Distribution: 40% Sydney, 25% Melbourne, 20% Brisbane, 15% Other
- Churn Risk Distribution: 15% High Risk, 25% Medium Risk, 60% Low Risk
- Active Cases: 5% of customers should have open cases
- Network Issues: 2% of customers affected by recent incidents

**Australian Context**
- Phone numbers: Australian mobile format (+61 4XX XXX XXX)
- Addresses: Major Australian cities with realistic postcodes
- Service plans: Mirror actual telco consumer plans (Mobile, NBN, etc.)
- Network infrastructure: Reference actual Australian cell tower locations

---

#### Cross-Project Integration Points

**Salesforce → Network ODS**
- Join on: CUSTOMER_ID, PHONE_NUMBER, IMSI
- Flow: Customer service issues → Network impact correlation
- Use case: "Show network incidents affecting customers with open cases"

**Salesforce → Braze**
- Join on: CUSTOMER_ID, EMAIL_ADDRESS, PHONE_NUMBER
- Flow: Customer profile + risk scores → Personalized campaigns
- Use case: "Trigger retention campaign for high churn risk customers"

**Network ODS → Braze**
- Join on: CUSTOMER_ID
- Flow: Network incidents → Proactive customer communications
- Use case: "Alert affected customers about network issues"

**End-to-End Scenario Flow**
1. Network incident occurs (ODS) → Affects specific customers
2. Snowflake correlates impact to customer profiles (Salesforce data)
3. High-value affected customers identified
4. Braze triggers proactive SMS/email communications
5. Customer calls support → Case created in Salesforce
6. Agent sees full context: network issue + proactive communication sent
7. Engagement data flows back to Snowflake for analysis

---

#### Implementation Considerations

**Data Consistency**
- All customer records must have consistent CUSTOMER_ID across all systems
- Phone numbers must be properly formatted for Australian context
- Ensure referential integrity between related records

**Privacy & Compliance**
- All data is synthetic for demo purposes
- Follow Australian privacy principles in data design
- Implement opt-in/opt-out flags for marketing communications

**Scalability**
- Design supports scaling from 10K to 100K+ customers
- Efficient indexing on join keys (CUSTOMER_ID, PHONE_NUMBER)
- Batch processing capabilities for large data updates

**Demo Scenarios**
- Pre-loaded historical data for realistic context
- Ability to trigger new incidents/cases during demo
- Clear cause-and-effect relationships for compelling storytelling

---

#### Version Control & Updates

**Version**: 1.0
**Last Updated**: [Current Date]
**Next Review**: After Phase 1 completion

**Change Log**
- v1.0: Initial schema design for cross-project integration

**Distribution**
- This document should be copied to all three Cursor projects
- Updates should be synchronized across projects
- Any schema changes require cross-project review

---

#### Validation Checklist

Before implementing in any project:
- [ ] CUSTOMER_ID format consistent across all systems
- [ ] Australian phone number format validated
- [ ] Referential integrity rules defined
- [ ] Demo scenario data generation planned
- [ ] Cross-project join points tested
- [ ] Privacy/opt-in flags implemented
- [ ] Volume targets aligned with system limits
