# Environment Configuration

This document outlines the secure connection methods for both Salesforce and Snowflake environments used in this PoC project.

**SECURITY NOTE**: All sensitive credentials are stored in external secrets files and NOT in this repository.

## Salesforce Environment

**Connection Details:**
- Environment: Developer Edition
- URL: `https://your-org-name.develop.my.salesforce.com`
- Authentication: OAuth 2.0 / Connected App (for programmatic access)
- Manual Login: Use credentials stored in `~/.secrets/salesforce_credentials.env`

**Programmatic Access:**
- Connected App configuration required for API access
- OAuth flows for secure authentication
- API permissions managed through Salesforce profiles/permission sets

### Data Cloud setup (must complete before connecting Snowflake)
- In Data Cloud, go to `Setup` and run the first‑time `Setup Assistant` to finish enabling Customer 360. Provisioning may take 30–60 minutes.
- After provisioning completes, open `Setup → External Integrations → Snowflake` and create the connection using the Snowflake service user and RSA key.
- Once this is done, Data Cloud areas like `Data Streams` and `Data Share Targets` will expose “New” actions for zero‑copy configuration.

#### Zero‑copy quick steps we executed for this project
1. Create Salesforce seed data (20 Accounts/Contacts) using the provided Python script (`Src/Python/salesforce_setup.py`).
2. In Data Cloud → Data Streams → New:
   - Select `Account` and set `Object Category = Other`, keep `Primary Key = Account ID`.
   - Select `Contact` and set `Object Category = Profile`, keep `Primary Key = Contact ID`.
   - Leave default fields selected (small demo volumes); save and Activate. Status may show `Processing` for a few minutes.
3. In Data Cloud → Data Share Targets → New:
   - Choose the Snowflake connection you created.
   - Select both `Account` and `Contact` DLOs; create/activate the share.
   - Notes:
     - Connection Name/API Name can be any unique label (e.g., `SnowflakeCanadaTrial` / `snowflake_telco_demo`).
     - Keep "Use Private Network Route" disabled on trial. Leave the optional `unloaddata` feature unchecked for this demo.
     - Reuse the same Snowflake service user `YOUR_SERVICE_USER`, RSA private key at `~/.ssh/rsa_key.p8`, and passphrase from `~/.secrets/snowflake_passphrase.txt`.
3b. In Data Cloud → Data Shares → New:
   - Target: select the Data Share Target you created (e.g., `SnowflakeCanadaTrial`).
   - Objects: add the DLOs (`Account_Home`, `Contact_Home`). Save and Activate.
   - Link the Data Share to the Data Share Target: open the Data Share → `Link/Unlink Data Share Target` → link to the target. Status should show Active/Linked.
4. In Snowflake, accept the inbound share and validate:
   ```bash
   export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat ~/.secrets/snowflake_passphrase.txt)
   snowsql -a YOUR_ACCOUNT_IDENTIFIER -u YOUR_SERVICE_USER -r ACCOUNTADMIN -w MYWH \
     --private-key-path ~/.ssh/rsa_key.p8 -q "
   SHOW SHARES LIKE '%';
   -- Identify PROVIDER_ACCOUNT and SHARE_NAME from the INBOUND share, then run:
   -- CREATE DATABASE IF NOT EXISTS SALESFORCE_DATA FROM SHARE <PROVIDER_ACCOUNT>.<SHARE_NAME>;
   -- USE DATABASE SALESFORCE_DATA; SHOW SCHEMAS; SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES;
   "
   ```

4b. UI alternative in Snowsight:
- Data Products → Private Sharing → Direct Shares → locate the Salesforce share → Get Data → name the database (e.g., `SALESFORCE_DATA`) → optionally grant to `PUBLIC`.

4c. SQL variant with quoted identifiers (what the UI generates):
```sql
-- Replace with your provider/share
CREATE DATABASE IDENTIFIER('"SALESFORCE_DATA"')
  FROM SHARE IDENTIFIER('YOUR_PROVIDER_ACCOUNT.YOUR_SHARE_NAME."YOUR_DATA_SHARE_TARGET_NAME"');

-- Optional grants for demo
GRANT IMPORTED PRIVILEGES ON DATABASE IDENTIFIER('"SALESFORCE_DATA"') TO ROLE ACCOUNTADMIN;
GRANT USAGE ON DATABASE IDENTIFIER('"SALESFORCE_DATA"') TO ROLE PUBLIC;

-- Validate
USE DATABASE IDENTIFIER('"SALESFORCE_DATA"');
SHOW SCHEMAS;
SELECT table_schema, table_name
FROM INFORMATION_SCHEMA.TABLES
ORDER BY table_schema, table_name;

-- Example row checks (names are case-sensitive; use IDENTIFIER)
SELECT COUNT(*)
FROM IDENTIFIER('"SALESFORCE_DATA"."schema_YOUR_SHARE_NAME"."Account_Home__dll"');
SELECT COUNT(*)
FROM IDENTIFIER('"SALESFORCE_DATA"."schema_YOUR_SHARE_NAME"."Contact_Home__dll"');
```

#### If the Data Share Target asks for OAuth Client ID/Secret
- Some orgs require OAuth for the Snowflake Data Share Target. Use a Snowflake-managed OAuth client:
  1. In Snowsight, run:
     ```sql
     CREATE OR REPLACE SECURITY INTEGRATION SALESFORCE_DC_OAUTH
       TYPE = OAUTH
       OAUTH_CLIENT = CUSTOM
       OAUTH_CLIENT_TYPE = 'CONFIDENTIAL'
       OAUTH_REDIRECT_URI = 'https://login.salesforce.com/services/cdpSnowflakeOAuthCallback'
       ENABLED = TRUE;
     ```
  2. In Snowsight UI: Admin → Security Integrations → `SALESFORCE_DC_OAUTH` → copy `Client ID` and click "Generate Client Secret" to obtain a secret.
     - Or programmatically:
       ```sql
       DESCRIBE SECURITY INTEGRATION SALESFORCE_DC_OAUTH;
       -- For secrets (returns JSON with OAUTH_CLIENT_ID and secrets):
       SELECT SYSTEM$SHOW_OAUTH_CLIENT_SECRETS('SALESFORCE_DC_OAUTH');
       ```
  3. In Data Cloud → Data Share Targets → New → Snowflake: paste `Client ID` and `Client Secret` along with your Account URL, then Save/Activate.
  4. Proceed with the share acceptance SQL above once the target is active.

#### OAuth login note (important for Developer/Trial)
- Service users (e.g., `YOUR_SERVICE_USER` with `TYPE=SERVICE`) cannot set a password, so interactive OAuth consent fails. Create a login user for consent and pre‑authorize a role:
  ```sql
  CREATE OR REPLACE USER SFDC_OAUTH_USER PASSWORD='StrongTempPassword1!' LOGIN_NAME='SFDC_OAUTH_USER'
    DEFAULT_WAREHOUSE=MYWH DEFAULT_ROLE=SYSADMIN MUST_CHANGE_PASSWORD=FALSE;
  GRANT ROLE SYSADMIN TO USER SFDC_OAUTH_USER;
  ALTER SECURITY INTEGRATION SALESFORCE_DC_OAUTH SET PRE_AUTHORIZED_ROLES_LIST=('SYSADMIN');
  ```
  Use `SFDC_OAUTH_USER` to sign in at the Snowflake OAuth prompt during Data Share Target creation.

#### Troubleshooting
- If `SHOW SHARES` lists the share but `CREATE DATABASE FROM SHARE` fails, ensure you quote the provider/share exactly as shown (case sensitive). Using `IDENTIFIER('provider."ShareName"')` is safest.
- If schemas are “not found”, run `SHOW SCHEMAS;` and `SELECT table_schema, table_name FROM INFORMATION_SCHEMA.TABLES;` to discover exact names, then reference with `IDENTIFIER(...)`.

## Snowflake Environment

**Connection Details (Trial):**
- Account: `YOUR_ACCOUNT_IDENTIFIER.snowflakecomputing.com`
- Environment Type: Free Trial (no network restrictions)
- Default Warehouse: `MYWH`
- Service Account: `YOUR_SERVICE_USER`
- Authentication: RSA Key Pair

**Secure Connection Method:**
```bash
# Load passphrase from secure file
export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat ~/.secrets/snowflake_passphrase.txt)

# Connect using key pair authentication
snowsql -a YOUR_ACCOUNT_IDENTIFIER -u YOUR_SERVICE_USER -r ACCOUNTADMIN -w MYWH \
        --private-key-path ~/.ssh/rsa_key.p8 \
        -q "YOUR_SQL_QUERY"
```

**For SQL Script Execution:**
```bash
export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat ~/.secrets/snowflake_passphrase.txt)
snowsql -a YOUR_ACCOUNT_IDENTIFIER -u YOUR_SERVICE_USER -r ACCOUNTADMIN -w MYWH \
        --private-key-path ~/.ssh/rsa_key.p8 \
        -f "Src/SQL/your_script.sql"
```

### Snowflake Environment (SE Demo)

**Connection Details (SE Demo):**
- Account Identifier: `YOUR_SE_DEMO_ACCOUNT`
- Account URL: `YOUR_SE_DEMO_ACCOUNT.snowflakecomputing.com`
- Human Admin User: `YOUR_ADMIN_USER` (password stored outside repo)
- Planned Service User: `SFDCDATACLOUD_SVC` (RSA key pair)
- Integration Role: `SFDCDATACLOUD_INT`
- Warehouse: `DC_INT_WH`

**Secure Password Handling:**
- Create `~/.secrets/snowflake_se_demo_password.txt` with your password (no trailing period as per note).
- Do not commit this file. It is referenced from local shells or the VS Code Snowflake extension.

**Optional CLI connection (human user via password):**
```bash
# Read password from secrets file (avoid interactive prompts)
export SNOWSQL_PWD=$(cat ~/.secrets/snowflake_se_demo_password.txt)
snowsql -a YOUR_SE_DEMO_ACCOUNT -u YOUR_ADMIN_USER -r ACCOUNTADMIN \
  -w DC_INT_WH -q "SELECT CURRENT_USER(), CURRENT_ACCOUNT(), CURRENT_ROLE(), CURRENT_WAREHOUSE();" -o friendly=true -o exit_on_error=true
```

Once the service user is created and its RSA key registered, you can reuse the same key file used for the trial environment:
```bash
export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat ~/.secrets/snowflake_passphrase.txt)
snowsql -a YOUR_SE_DEMO_ACCOUNT -u SFDCDATACLOUD_SVC -r SFDCDATACLOUD_INT -w DC_INT_WH \
  --private-key-path ~/.ssh/rsa_key.p8 -q "SELECT CURRENT_USER(), CURRENT_ROLE();"
```

If you prefer using the helper script `Src/SQL/snowflake_connect.sh`, you can override its defaults via environment variables at runtime without editing the file:
```bash
ACCOUNT=YOUR_SE_DEMO_ACCOUNT USER=SFDCDATACLOUD_SVC ROLE=SFDCDATACLOUD_INT WAREHOUSE=DC_INT_WH \
  ./Src/SQL/snowflake_connect.sh -q "SELECT CURRENT_ACCOUNT(), CURRENT_WAREHOUSE();"
```

## Required Secrets Files

The following files contain sensitive information and must be created locally:

1. **`~/.secrets/snowflake_passphrase.txt`** - Contains the RSA private key passphrase
2. **`~/.secrets/salesforce_credentials.env`** - Contains Salesforce login credentials including a security token

**Setup completed**: The YOUR_SERVICE_USER user has been created with the appropriate RSA public key and ACCOUNTADMIN privileges.