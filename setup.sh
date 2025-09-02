#!/bin/bash
# Setup script for Salesforce Data Cloud + Snowflake Demo
# This script helps configure the environment after cloning the repository

set -e  # Exit on any error

echo "🚀 Setting up Salesforce Data Cloud + Snowflake Demo Environment"
echo "================================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "ℹ️  $1"
}

# Step 1: Create secrets directory
echo -e "\n📁 Creating secrets directory..."
if [ ! -d "$HOME/.secrets" ]; then
    mkdir -p "$HOME/.secrets"
    chmod 700 "$HOME/.secrets"
    print_success "Created ~/.secrets directory"
else
    print_info "Secrets directory already exists"
fi

# Step 2: Copy credential templates
echo -e "\n📋 Setting up credential templates..."

# Salesforce credentials
if [ ! -f "$HOME/.secrets/salesforce_credentials.env" ]; then
    if [ -f "secrets-template/salesforce_credentials.env.template" ]; then
        cp "secrets-template/salesforce_credentials.env.template" "$HOME/.secrets/salesforce_credentials.env"
        chmod 600 "$HOME/.secrets/salesforce_credentials.env"
        print_success "Created ~/.secrets/salesforce_credentials.env"
        print_warning "Edit this file with your Salesforce credentials"
    else
        print_error "Template file not found: secrets-template/salesforce_credentials.env.template"
    fi
else
    print_info "Salesforce credentials file already exists"
fi

# Snowflake passphrase
if [ ! -f "$HOME/.secrets/snowflake_passphrase.txt" ]; then
    if [ -f "secrets-template/snowflake_passphrase.txt.template" ]; then
        cp "secrets-template/snowflake_passphrase.txt.template" "$HOME/.secrets/snowflake_passphrase.txt"
        chmod 600 "$HOME/.secrets/snowflake_passphrase.txt"
        print_success "Created ~/.secrets/snowflake_passphrase.txt"
        print_warning "Edit this file with your RSA private key passphrase"
    else
        print_error "Template file not found: secrets-template/snowflake_passphrase.txt.template"
    fi
else
    print_info "Snowflake passphrase file already exists"
fi

# SE Demo password (optional)
if [ ! -f "$HOME/.secrets/snowflake_se_demo_password.txt" ]; then
    if [ -f "secrets-template/snowflake_se_demo_password.txt.template" ]; then
        cp "secrets-template/snowflake_se_demo_password.txt.template" "$HOME/.secrets/snowflake_se_demo_password.txt"
        chmod 600 "$HOME/.secrets/snowflake_se_demo_password.txt"
        print_success "Created ~/.secrets/snowflake_se_demo_password.txt"
        print_warning "Edit this file with your SE demo password (optional)"
    else
        print_error "Template file not found: secrets-template/snowflake_se_demo_password.txt.template"
    fi
else
    print_info "SE demo password file already exists"
fi

# Step 3: Check for RSA keys
echo -e "\n🔐 Checking for RSA key pair..."
if [ ! -f "$HOME/.ssh/rsa_key.p8" ]; then
    print_warning "RSA private key not found at ~/.ssh/rsa_key.p8"
    echo "To generate a new RSA key pair, run:"
    echo "  ssh-keygen -t rsa -b 2048 -m PEM -f ~/.ssh/rsa_key.p8 -N \"your_passphrase\""
    echo "  openssl rsa -in ~/.ssh/rsa_key.p8 -pubout -out ~/.ssh/rsa_key_public.pem"
else
    print_success "RSA private key found"
    if [ ! -f "$HOME/.ssh/rsa_key_public.pem" ]; then
        print_warning "Public key not found. Extracting from private key..."
        openssl rsa -in "$HOME/.ssh/rsa_key.p8" -pubout -out "$HOME/.ssh/rsa_key_public.pem" 2>/dev/null && \
            print_success "Extracted public key to ~/.ssh/rsa_key_public.pem" || \
            print_error "Failed to extract public key. Check your private key file."
    else
        print_success "RSA public key found"
    fi
fi

# Step 4: Check Python dependencies
echo -e "\n🐍 Checking Python dependencies..."
if command -v python3 &> /dev/null; then
    print_success "Python 3 is installed"
    
    if [ -f "requirements.txt" ]; then
        print_info "Installing Python dependencies..."
        pip3 install -r requirements.txt
        print_success "Python dependencies installed"
    else
        print_error "requirements.txt not found"
    fi
else
    print_error "Python 3 is not installed"
fi

# Step 5: Check SnowSQL
echo -e "\n❄️  Checking SnowSQL installation..."
if command -v snowsql &> /dev/null; then
    print_success "SnowSQL is installed"
else
    print_warning "SnowSQL not found"
    echo "To install SnowSQL, visit: https://docs.snowflake.com/en/user-guide/snowsql-install-config.html"
fi

# Step 6: Make scripts executable
echo -e "\n🛠️  Making scripts executable..."
if [ -f "Src/SQL/snowflake_connect.sh" ]; then
    chmod +x "Src/SQL/snowflake_connect.sh"
    print_success "Made snowflake_connect.sh executable"
fi

# Step 7: Summary and next steps
echo -e "\n📝 SETUP SUMMARY"
echo "================="
print_info "✅ Secrets directory created: ~/.secrets/"
print_info "✅ Credential templates copied"
print_info "✅ Scripts made executable"

echo -e "\n🔧 NEXT STEPS"
echo "============="
echo "1. Edit credential files with your actual values:"
echo "   - ~/.secrets/salesforce_credentials.env"
echo "   - ~/.secrets/snowflake_passphrase.txt"
echo "   - ~/.secrets/snowflake_se_demo_password.txt (if using SE demo)"
echo ""
echo "2. Generate RSA key pair (if not done):"
echo "   ssh-keygen -t rsa -b 2048 -m PEM -f ~/.ssh/rsa_key.p8 -N \"your_passphrase\""
echo "   openssl rsa -in ~/.ssh/rsa_key.p8 -pubout -out ~/.ssh/rsa_key_public.pem"
echo ""
echo "3. Update placeholder values in configuration files:"
echo "   - Cursor Rules/environment.md"
echo "   - Src/SQL/setup_snowflake.sql"
echo "   - Src/SQL/snowflake_connect.sh"
echo ""
echo "4. Run Snowflake setup:"
echo "   snowsql -a YOUR_ACCOUNT -u YOUR_USER -r ACCOUNTADMIN -f \"Src/SQL/setup_snowflake.sql\""
echo ""
echo "5. Generate Salesforce test data:"
echo "   python Src/Python/salesforce_setup.py"
echo ""
echo "📖 For detailed instructions, see README.md"

print_success "Setup script completed!"
echo ""
