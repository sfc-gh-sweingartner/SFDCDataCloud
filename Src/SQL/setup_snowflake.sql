-- Create warehouse
CREATE OR REPLACE WAREHOUSE MYWH 
WITH WAREHOUSE_SIZE = 'XSMALL' 
AUTO_SUSPEND = 60 
AUTO_RESUME = TRUE;

-- Create the service user (replace YOUR_SERVICE_USER with your preferred username)
CREATE OR REPLACE USER  YOUR_SERVICE_USER
  EMAIL = 'your.email@yourcompany.com'
  DEFAULT_WAREHOUSE = MYWH
  DEFAULT_ROLE = ACCOUNTADMIN
  RSA_PUBLIC_KEY = '-----BEGIN PUBLIC KEY-----
YOUR_RSA_PUBLIC_KEY_CONTENT_HERE
-----END PUBLIC KEY-----'
  TYPE = SERVICE 
  COMMENT = 'Service user for Data Cloud integration and Python scripts';

-- Grant ACCOUNTADMIN role to the new user
GRANT ROLE ACCOUNTADMIN TO USER YOUR_SERVICE_USER;

-- Test the setup
SELECT 'Setup completed successfully' AS status;


-- =============================
-- SE Demo Environment Bootstrap
-- =============================
-- This section creates a minimal, least‑privilege setup for the SE demo account
-- Account Identifier: SFSENORTHAMERICA-DEMO_SWEINGARTNER_CA
-- Human admin: SWEINGARTNER (password-based interactive user)
-- Service user: SFDCDATACLOUD_SVC (RSA key pair)
-- Role: SFDCDATACLOUD_INT
-- Warehouse: DC_INT_WH

USE ROLE ACCOUNTADMIN;

-- 1) Role for integration
CREATE ROLE IF NOT EXISTS SFDCDATACLOUD_INT COMMENT='Role for Salesforce Data Cloud integration and demo queries';

-- 2) Warehouse for integration
CREATE WAREHOUSE IF NOT EXISTS DC_INT_WH WITH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Small, auto-suspend warehouse for integration testing';
-- Ensure desired settings if warehouse already existed
ALTER WAREHOUSE DC_INT_WH SET WAREHOUSE_SIZE='XSMALL', AUTO_SUSPEND=60, AUTO_RESUME=TRUE, COMMENT='Small, auto-suspend warehouse for integration testing';

-- 3) Optional working database for internal objects (derivations, temp stages)
CREATE DATABASE IF NOT EXISTS SFDCDATACLOUD COMMENT='Local working DB for demo-derived objects';

-- 4) Grants to the integration role
GRANT USAGE ON WAREHOUSE DC_INT_WH TO ROLE SFDCDATACLOUD_INT;
GRANT USAGE ON DATABASE SFDCDATACLOUD TO ROLE SFDCDATACLOUD_INT;
GRANT USAGE ON SCHEMA SFDCDATACLOUD.PUBLIC TO ROLE SFDCDATACLOUD_INT;
-- (Optional broader grants for convenience)
-- GRANT USAGE ON ALL SCHEMAS IN DATABASE SFDCDATACLOUD TO ROLE SFDCDATACLOUD_INT;
-- GRANT USAGE ON FUTURE SCHEMAS IN DATABASE SFDCDATACLOUD TO ROLE SFDCDATACLOUD_INT;

-- 5) Service (non-human) user for integration (RSA key to be set after creation)
CREATE USER IF NOT EXISTS SFDCDATACLOUD_SVC
  LOGIN_NAME = 'SFDCDATACLOUD_SVC'
  DISPLAY_NAME = 'SFDCDATACLOUD Service User'
  COMMENT = 'Non-human service user for Salesforce Data Cloud integration'
  DEFAULT_ROLE = SFDCDATACLOUD_INT
  DEFAULT_WAREHOUSE = DC_INT_WH
  TYPE = SERVICE;

-- Grant role to service user
GRANT ROLE SFDCDATACLOUD_INT TO USER SFDCDATACLOUD_SVC;

-- After you have the PEM public key, set it like this:
-- ALTER USER SFDCDATACLOUD_SVC SET RSA_PUBLIC_KEY = '-----BEGIN PUBLIC KEY-----\n...\n-----END PUBLIC KEY-----';

-- If/when a Salesforce Data Cloud INBOUND share is linked and a database is created from it (e.g., "SALESFORCE_DATA"),
-- grant imported privileges to the integration role so the service user can read shared objects:
-- GRANT IMPORTED PRIVILEGES ON DATABASE "SALESFORCE_DATA" TO ROLE SFDCDATACLOUD_INT;
