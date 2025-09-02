#!/usr/bin/env python3
"""
Salesforce Setup Script for Telco Demo Phase 0
Creates initial test data: 20 Accounts with corresponding Contacts
"""

import os
import json
from datetime import datetime
from simple_salesforce import Salesforce
from dotenv import load_dotenv
import random

# Load environment variables from secrets file
secrets_file = os.path.expanduser('~/.secrets/salesforce_credentials.env')
if os.path.exists(secrets_file):
    load_dotenv(secrets_file)

class SalesforceDataGenerator:
    def __init__(self):
        """Initialize Salesforce connection using environment variables"""
        try:
            # Get credentials from environment
            username = os.getenv('SALESFORCE_USERNAME')
            password = os.getenv('SALESFORCE_PASSWORD') 
            security_token = os.getenv('SALESFORCE_SECURITY_TOKEN')
            
            if not username or not password:
                raise ValueError("Missing Salesforce credentials in environment variables")
            
            self.sf = Salesforce(
                username=username,
                password=password,
                security_token=security_token
            )
            print(f"✅ Connected to Salesforce: {self.sf.sf_instance}")
        except Exception as e:
            print(f"❌ Failed to connect to Salesforce: {e}")
            raise

    def generate_test_accounts(self, count=20):
        """Generate test accounts for demo"""
        
        cities = ['Sydney', 'Melbourne', 'Brisbane', 'Perth', 'Adelaide', 'Canberra', 'Toronto', 'Vancouver']
        business_types = ['Technology', 'Manufacturing', 'Retail', 'Healthcare', 'Finance', 'Education']
        
        accounts = []
        for i in range(1, count + 1):
            city = random.choice(cities)
            account_data = {
                'Name': f'Demo Account {i:03d} - {random.choice(business_types)}',
                'BillingStreet': f'{random.randint(1, 999)} {random.choice(["Collins", "George", "Queen", "King", "Market", "Pitt"])} Street',
                'BillingCity': city,
                'BillingPostalCode': f'{random.randint(1000, 9999)}',
                'Phone': f'04{random.randint(10000000, 99999999)}',
                'Industry': random.choice(business_types),
                'NumberOfEmployees': random.randint(50, 5000),
                'AnnualRevenue': random.randint(1000000, 50000000),
                'Description': f'Phase 0 demo account created {datetime.now().strftime("%Y-%m-%d %H:%M:%S")}',
                'Type': 'Customer'
            }
            accounts.append(account_data)
        
        return accounts

    def generate_test_contacts(self, account_ids):
        """Generate contacts for the created accounts"""
        
        first_names = ['Sarah', 'Michael', 'Emma', 'James', 'Olivia', 'William', 'Ava', 'Benjamin', 'Isabella', 'Lucas']
        last_names = ['Johnson', 'Smith', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez']
        titles = ['CEO', 'CTO', 'IT Manager', 'Operations Manager', 'Account Manager', 'Technical Lead']
        
        contacts = []
        for account_id in account_ids:
            # Create 1-2 contacts per account
            num_contacts = random.randint(1, 2)
            
            for _ in range(num_contacts):
                first_name = random.choice(first_names)
                last_name = random.choice(last_names)
                
                contact_data = {
                    'AccountId': account_id,
                    'FirstName': first_name,
                    'LastName': last_name,
                    'Email': f'{first_name.lower()}.{last_name.lower()}@demo-telco.com',
                    'Phone': f'04{random.randint(10000000, 99999999)}',
                    'Title': random.choice(titles),
                    'Department': random.choice(['IT', 'Operations', 'Executive', 'Customer Service']),
                    'Description': f'Phase 0 demo contact created {datetime.now().strftime("%Y-%m-%d %H:%M:%S")}'
                }
                contacts.append(contact_data)
        
        return contacts

    def get_state_for_city(self, city):
        """Map Australian cities to states"""
        city_state_map = {
            'Sydney': 'NSW',
            'Melbourne': 'VIC',
            'Brisbane': 'QLD', 
            'Perth': 'WA',
            'Adelaide': 'SA',
            'Canberra': 'ACT'
        }
        return city_state_map.get(city, 'NSW')

    def create_accounts(self, accounts):
        """Create accounts in Salesforce"""
        created_accounts = []
        
        print(f"\n📝 Creating {len(accounts)} test accounts...")
        
        for i, account in enumerate(accounts, 1):
            try:
                result = self.sf.Account.create(account)
                if result['success']:
                    created_accounts.append(result['id'])
                    print(f"✅ Account {i}/{len(accounts)}: {account['Name']} (ID: {result['id']})")
                else:
                    print(f"❌ Failed to create account {i}: {result}")
            except Exception as e:
                print(f"❌ Error creating account {i}: {e}")
        
        return created_accounts

    def create_contacts(self, contacts):
        """Create contacts in Salesforce"""
        created_contacts = []
        
        print(f"\n📝 Creating {len(contacts)} test contacts...")
        
        for i, contact in enumerate(contacts, 1):
            try:
                result = self.sf.Contact.create(contact)
                if result['success']:
                    created_contacts.append(result['id'])
                    print(f"✅ Contact {i}/{len(contacts)}: {contact['FirstName']} {contact['LastName']} (ID: {result['id']})")
                else:
                    print(f"❌ Failed to create contact {i}: {result}")
            except Exception as e:
                print(f"❌ Error creating contact {i}: {e}")
        
        return created_contacts

    def validate_data(self, account_ids, contact_ids):
        """Validate created data"""
        print(f"\n🔍 Validating created data...")
        
        # Query accounts
        account_ids_str = "', '".join(account_ids)
        account_query = f"SELECT Id, Name, BillingCity, Phone FROM Account WHERE Id IN ('{account_ids_str}')"
        accounts_result = self.sf.query(account_query)
        
        # Query contacts  
        contact_ids_str = "', '".join(contact_ids)
        contact_query = f"SELECT Id, FirstName, LastName, Email, Account.Name FROM Contact WHERE Id IN ('{contact_ids_str}')"
        contacts_result = self.sf.query(contact_query)
        
        print(f"✅ Verified {accounts_result['totalSize']} accounts in Salesforce")
        print(f"✅ Verified {contacts_result['totalSize']} contacts in Salesforce")
        
        # Sample data preview
        if accounts_result['records']:
            print(f"\n📊 Sample Account: {accounts_result['records'][0]['Name']} - {accounts_result['records'][0]['BillingCity']}")
        
        if contacts_result['records']:
            contact = contacts_result['records'][0] 
            print(f"📊 Sample Contact: {contact['FirstName']} {contact['LastName']} ({contact['Account']['Name']})")
        
        return {
            'accounts_created': len(account_ids),
            'contacts_created': len(contact_ids),
            'accounts_verified': accounts_result['totalSize'],
            'contacts_verified': contacts_result['totalSize']
        }

def main():
    """Main execution function"""
    print("🚀 Starting Salesforce Phase 0 Data Generation")
    print("=" * 50)
    
    try:
        # Initialize generator
        generator = SalesforceDataGenerator()
        
        # Generate test data
        accounts = generator.generate_test_accounts(20)
        print(f"📋 Generated {len(accounts)} account definitions")
        
        # Create accounts
        account_ids = generator.create_accounts(accounts)
        
        if not account_ids:
            print("❌ No accounts created. Stopping.")
            return
        
        # Generate and create contacts
        contacts = generator.generate_test_contacts(account_ids)
        contact_ids = generator.create_contacts(contacts)
        
        # Validate data
        results = generator.validate_data(account_ids, contact_ids)
        
        # Summary
        print("\n" + "=" * 50)
        print("📈 PHASE 0 DATA GENERATION SUMMARY")
        print("=" * 50)
        print(f"Accounts Created: {results['accounts_created']}")
        print(f"Contacts Created: {results['contacts_created']}")
        print(f"Total Records: {results['accounts_created'] + results['contacts_created']}")
        print("\n✅ Phase 0 Salesforce setup complete!")
        print("🔄 Ready for Data Cloud zero-copy configuration")
        
    except Exception as e:
        print(f"\n❌ Script failed: {e}")
        return 1
    
    return 0

if __name__ == "__main__":
    exit(main())
