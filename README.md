# Salesforce Data Cloud + Snowflake Integration Demo

This repository contains a demonstration of zero-copy data sharing between Salesforce Data Cloud and Snowflake, with optional Braze integration for marketing automation and closed-loop analytics.

## 🔒 Security Notice

**This repository has been sanitized for public sharing.** All sensitive credentials, account identifiers, and personal information have been replaced with placeholder values. Before using this code, you must configure your own credentials and connection details.

## 🎯 Project Overview

This demo showcases:
- **Phase 0**: Environment validation and connectivity testing
- **Phase 1**: Salesforce Data Cloud → Snowflake zero-copy data sharing
- **Phase 2**: Network Operations Data integration with customer records
- **Phase 3**: Braze marketing activation with engagement analytics
- **Phase 4**: Autonomous network operations simulation

### Use Cases Demonstrated
- Network fault detection → proactive customer communications
- Customer retention analytics and marketing automation
- Real-time data sharing without ETL pipelines
- Closed-loop marketing attribution analysis

## 📋 Prerequisites

### Salesforce Environment
- Developer Edition org with Data Cloud enabled
- Completed Data Cloud Setup Assistant (30-60 minute provisioning)
- Connected App configured for API access
- Sample data: 20 Accounts + Contacts (generated via Python script)

### Snowflake Environment
- Trial account (recommended for initial setup - no IP restrictions)
- OR SE Demo account (with proper network configuration)
- RSA key pair for service user authentication
- Default warehouse and database configured

### Development Tools
- Python 3.11+ with required packages (see `requirements.txt`)
- SnowSQL CLI tool
- Git for version control

## 🚀 Quick Setup Guide

### 1. Clone and Configure Secrets

```bash
git clone <this-repository>
cd SFDCDataCloud

# Create secrets directory
mkdir -p ~/.secrets

# Copy and configure credential templates
cp secrets-template/salesforce_credentials.env.template ~/.secrets/salesforce_credentials.env
cp secrets-template/snowflake_passphrase.txt.template ~/.secrets/snowflake_passphrase.txt
cp secrets-template/snowflake_se_demo_password.txt.template ~/.secrets/snowflake_se_demo_password.txt

# Edit each file with your actual credentials
nano ~/.secrets/salesforce_credentials.env
nano ~/.secrets/snowflake_passphrase.txt
nano ~/.secrets/snowflake_se_demo_password.txt
```

### 2. Generate RSA Key Pair

```bash
# Generate RSA private key
ssh-keygen -t rsa -b 2048 -m PEM -f ~/.ssh/rsa_key.p8 -N "your_passphrase"

# Extract public key for Snowflake
openssl rsa -in ~/.ssh/rsa_key.p8 -pubout -out ~/.ssh/rsa_key_public.pem
```

### 3. Update Configuration Files

Replace placeholder values in these files with your actual information:

#### `Cursor Rules/environment.md`
- `YOUR_ACCOUNT_IDENTIFIER` → Your Snowflake account identifier
- `YOUR_SERVICE_USER` → Your chosen service username
- `YOUR_SE_DEMO_ACCOUNT` → Your SE demo account (if applicable)
- `YOUR_ADMIN_USER` → Your Snowflake admin username
- `https://your-org-name.develop.my.salesforce.com` → Your Salesforce org URL

#### `Src/SQL/setup_snowflake.sql`
- `YOUR_SERVICE_USER` → Your chosen service username
- `your.email@yourcompany.com` → Your email address
- `YOUR_RSA_PUBLIC_KEY_CONTENT_HERE` → Contents of `~/.ssh/rsa_key_public.pem`

#### `Src/SQL/snowflake_connect.sh`
- `YOUR_ACCOUNT_IDENTIFIER` → Your Snowflake account identifier
- `YOUR_SERVICE_USER` → Your chosen service username

### 4. Install Dependencies

```bash
pip install -r requirements.txt
```

### 5. Setup Snowflake Environment

```bash
# Make script executable
chmod +x Src/SQL/snowflake_connect.sh

# Run setup script
export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat ~/.secrets/snowflake_passphrase.txt)
snowsql -a YOUR_ACCOUNT_IDENTIFIER -u YOUR_ADMIN_USER -r ACCOUNTADMIN \\
        -f "Src/SQL/setup_snowflake.sql"
```

### 6. Generate Salesforce Test Data

```bash
python Src/Python/salesforce_setup.py
```

### 7. Configure Data Cloud Zero-Copy Sharing

Follow the detailed steps in `Cursor Rules/environment.md` to:
1. Complete Data Cloud Setup Assistant
2. Configure Snowflake connection in Data Cloud
3. Create Data Streams for Account and Contact objects
4. Set up Data Share Targets
5. Accept and configure the share in Snowflake

## 📁 Project Structure

```
├── Cursor Rules/           # Project documentation and requirements
│   ├── environment.md      # Environment setup and connection details
│   ├── Functional Requirements.md
│   ├── Technical Requirements.md
│   ├── Identity and Data Model Design.md
│   └── Project Plan.md
├── Reference/              # Background research and design documents
├── Src/
│   ├── Python/
│   │   └── salesforce_setup.py    # Test data generation script
│   └── SQL/
│       ├── setup_snowflake.sql    # Snowflake environment setup
│       └── snowflake_connect.sh   # Connection helper script
├── secrets-template/       # Template files for credentials
├── requirements.txt        # Python dependencies
└── README.md              # This file
```

## 🔧 Configuration Details

### RSA Key Authentication
This project uses RSA key pair authentication for secure, non-interactive Snowflake connections. The public key is registered with your Snowflake service user, while the private key and passphrase remain local.

### Secrets Management
All sensitive credentials are stored in `~/.secrets/` directory outside the repository:
- `salesforce_credentials.env` - Salesforce username, password, and security token
- `snowflake_passphrase.txt` - RSA private key passphrase
- `snowflake_se_demo_password.txt` - SE demo account password (if applicable)

### Environment Variables
Key environment variables used by scripts:
- `SNOWSQL_PRIVATE_KEY_PASSPHRASE` - Auto-loaded from secrets file
- `ACCOUNT`, `USER`, `ROLE`, `WAREHOUSE` - Override connection defaults

## 🎮 Demo Scenarios

### Phase 0: Connectivity Validation
- Test Salesforce API access
- Verify Snowflake authentication
- Validate Data Cloud provisioning

### Phase 1: Zero-Copy Foundation
- Configure live data sharing from Salesforce to Snowflake
- Query shared Account and Contact data
- Demonstrate real-time data access without ETL

### Phase 2: Network Operations Integration
- Simulate network fault scenarios
- Join customer data with network status
- Generate proactive communication lists

### Phase 3: Marketing Automation
- Send customer segments to Braze
- Execute targeted campaigns
- Track engagement metrics back to Snowflake

### Phase 4: Autonomous Operations
- Implement automated response triggers
- Add ML-driven insights
- Demonstrate Level 4 autonomous behavior

## 🐛 Troubleshooting

### Common Issues

**Zero-copy share not appearing:**
- Ensure Data Cloud Setup Assistant completed fully
- Verify RSA key registration in Snowflake
- Check account permissions and network connectivity

**Authentication failures:**
- Verify passphrase matches private key
- Confirm public key registration in Snowflake user profile
- Check account identifier format

**Python script errors:**
- Confirm Salesforce credentials and security token
- Verify simple-salesforce package installation
- Check org permissions for API access

### Debug Commands

```bash
# Test Snowflake connection
./Src/SQL/snowflake_connect.sh -q "SELECT CURRENT_USER(), CURRENT_ACCOUNT();"

# Test Salesforce connection
python -c "from simple_salesforce import Salesforce; print('Connection test')"

# List available shares
./Src/SQL/snowflake_connect.sh -q "SHOW SHARES;"
```

## 📝 Documentation

Detailed technical and functional requirements are available in the `Cursor Rules/` directory:
- **Environment Configuration**: Complete setup instructions and troubleshooting
- **Functional Requirements**: Use cases, acceptance criteria, and demo scenarios  
- **Technical Requirements**: Architecture, data volumes, and integration patterns
- **Identity and Data Model Design**: Data schema and joining strategies
- **Project Plan**: Phased delivery approach and milestones

## 🤝 Contributing

This is a demonstration project for Snowflake and Salesforce integration patterns. When contributing:
1. Never commit real credentials or account identifiers
2. Update documentation for any new configuration requirements
3. Test all changes with sanitized/placeholder data
4. Follow the phased development approach outlined in project documentation

## ⚠️ Important Notes

- **Security**: This codebase has been sanitized for sharing. All placeholder values must be replaced with your actual credentials before use.
- **Scope**: This is a demonstration/proof-of-concept, not production-ready code.
- **Data**: Uses synthetic test data suitable for demo environments only.
- **Regions**: Configured for ca-central-1 but can be adapted for other regions.
- **Environments**: Designed for Salesforce Developer Edition and Snowflake Trial accounts.

## 📞 Support

For questions about this demo:
1. Review the troubleshooting section above
2. Check the detailed documentation in `Cursor Rules/`
3. Verify your environment meets all prerequisites
4. Ensure all placeholder values have been replaced with actual credentials

---

**Note**: This project demonstrates integration patterns between Salesforce Data Cloud and Snowflake. Adapt the configuration and credentials for your specific environment before use.
