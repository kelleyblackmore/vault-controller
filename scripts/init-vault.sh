#!/bin/bash

# Vault Initialization Script
# This script initializes the Vault server and creates the root token

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Vault is running
check_vault() {
    print_status "Checking Vault server..."
    if ! curl -s http://localhost:8200/v1/sys/health > /dev/null 2>&1; then
        print_error "Vault server is not running. Please start the services first."
        exit 1
    fi
    print_success "Vault server is running"
}

# Check if Vault is already initialized
check_initialized() {
    print_status "Checking if Vault is already initialized..."
    
    if [ -f "vault/init.json" ]; then
        print_warning "Vault appears to be already initialized. Found init.json"
        read -p "Do you want to reinitialize? This will destroy existing data! (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Skipping initialization"
            return 0
        fi
        rm -f vault/init.json
    fi
}

# Initialize Vault
initialize_vault() {
    print_status "Initializing Vault server..."
    
    # Set Vault address
    export VAULT_ADDR="http://localhost:8200"
    
    # Initialize Vault with 5 key shares and 3 key threshold
    vault operator init \
        -key-shares=5 \
        -key-threshold=3 \
        -format=json > vault/init.json
    
    print_success "Vault initialized successfully"
}

# Extract and save keys
save_keys() {
    print_status "Extracting and saving keys..."
    
    # Extract keys from init.json
    jq -r '.unseal_keys_hex[]' vault/init.json > vault/keys.txt
    jq -r '.unseal_keys_b64[]' vault/init.json > vault/keys_base64.txt
    jq -r '.root_token' vault/init.json > vault/root_token.txt
    
    # Set proper permissions
    chmod 600 vault/keys.txt
    chmod 600 vault/keys_base64.txt
    chmod 600 vault/root_token.txt
    chmod 600 vault/init.json
    
    print_success "Keys saved to vault/ directory"
}

# Unseal Vault
unseal_vault() {
    print_status "Unsealing Vault server..."
    
    # Set Vault address
    export VAULT_ADDR="http://localhost:8200"
    
    # Read the first 3 keys for unsealing
    keys=($(head -3 vault/keys.txt))
    
    for key in "${keys[@]}"; do
        vault operator unseal "$key"
    done
    
    print_success "Vault unsealed successfully"
}

# Login with root token
login_root() {
    print_status "Logging in with root token..."
    
    root_token=$(cat vault/root_token.txt)
    export VAULT_TOKEN="$root_token"
    
    # Test login
    if vault token lookup > /dev/null 2>&1; then
        print_success "Successfully logged in as root"
    else
        print_error "Failed to login with root token"
        exit 1
    fi
}

# Enable audit logging
enable_audit() {
    print_status "Enabling audit logging..."
    
    vault audit enable file file_path=/vault/logs/audit.log
    print_success "Audit logging enabled"
}

# Enable secrets engines
enable_secrets_engines() {
    print_status "Enabling secrets engines..."
    
    # Enable KV v2 secrets engine
    vault secrets enable -path=secret kv-v2
    
    # Enable database secrets engine
    vault secrets enable database
    
    # Enable PKI secrets engine
    vault secrets enable pki
    
    # Enable transit secrets engine
    vault secrets enable transit
    
    print_success "Secrets engines enabled"
}

# Create initial secrets structure
create_secrets_structure() {
    print_status "Creating initial secrets structure..."
    
    # Create secret paths
    vault kv put secret/dev/app1/database \
        username="dev_user" \
        password="dev_password" \
        host="localhost" \
        port="5432"
    
    vault kv put secret/prod/app1/database \
        username="prod_user" \
        password="prod_password" \
        host="prod-db.example.com" \
        port="5432"
    
    vault kv put secret/ops/monitoring \
        api_key="monitoring_key_123" \
        endpoint="https://monitoring.example.com"
    
    vault kv put secret/public/info \
        version="1.0.0" \
        environment="development"
    
    print_success "Initial secrets structure created"
}

# Display initialization information
display_info() {
    print_success "Vault initialization completed successfully!"
    echo
    echo "Important Information:"
    echo "====================="
    echo "Root Token:           $(cat vault/root_token.txt)"
    echo "Keys Location:        vault/keys.txt"
    echo "Init Data:           vault/init.json"
    echo
    echo "WARNING: Keep these files secure!"
    echo "================================="
    echo "- vault/root_token.txt contains the root token"
    echo "- vault/keys.txt contains the unseal keys"
    echo "- vault/init.json contains all initialization data"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Configure LDAP:       ./scripts/configure-ldap.sh"
    echo "2. Setup policies:       ./scripts/setup-policies.sh"
    echo "3. Create more secrets:  ./scripts/create-secrets.sh"
    echo
    echo "Vault UI: http://localhost:8200"
    echo "Login with the root token above"
}

# Main execution
main() {
    echo "=========================================="
    echo "    Vault Initialization Script"
    echo "=========================================="
    echo
    
    check_vault
    check_initialized
    initialize_vault
    save_keys
    unseal_vault
    login_root
    enable_audit
    enable_secrets_engines
    create_secrets_structure
    display_info
}

# Run main function
main "$@"
