#!/bin/bash

# Policy Setup Script for Vault
# This script loads all RBAC policies into Vault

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

# Check if Vault is running and accessible
check_vault() {
    print_status "Checking Vault server..."
    if ! curl -s http://localhost:8200/v1/sys/health > /dev/null 2>&1; then
        print_error "Vault server is not running. Please start the services first."
        exit 1
    fi
    print_success "Vault server is running"
}

# Check if root token exists
check_root_token() {
    print_status "Checking root token..."
    if [ ! -f "vault/root_token.txt" ]; then
        print_error "Root token not found. Please run init-vault.sh first."
        exit 1
    fi
    
    root_token=$(cat vault/root_token.txt)
    export VAULT_TOKEN="$root_token"
    
    # Test token
    if ! vault token lookup > /dev/null 2>&1; then
        print_error "Invalid root token. Please check vault/root_token.txt"
        exit 1
    fi
    
    print_success "Root token is valid"
}

# Load admin policy
load_admin_policy() {
    print_status "Loading admin policy..."
    
    vault policy write admin-policy vault/policies/admin-policy.hcl
    print_success "Admin policy loaded"
}

# Load developer policy
load_developer_policy() {
    print_status "Loading developer policy..."
    
    vault policy write developer-policy vault/policies/developer-policy.hcl
    print_success "Developer policy loaded"
}

# Load operations policy
load_operations_policy() {
    print_status "Loading operations policy..."
    
    vault policy write operations-policy vault/policies/operations-policy.hcl
    print_success "Operations policy loaded"
}

# Load readonly policy
load_readonly_policy() {
    print_status "Loading readonly policy..."
    
    vault policy write readonly-policy vault/policies/readonly-policy.hcl
    print_success "Readonly policy loaded"
}

# Create additional policies
create_additional_policies() {
    print_status "Creating additional policies..."
    
    # Create a policy for database administrators
    cat > vault/policies/db-admin-policy.hcl << 'EOF'
# Database Administrator Policy
# This policy grants access to database-related secrets and operations

# Database secrets - full access
path "secret/db/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Database secrets engine
path "database/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
EOF

    vault policy write db-admin-policy vault/policies/db-admin-policy.hcl
    print_success "Database admin policy created"
    
    # Create a policy for security team
    cat > vault/policies/security-policy.hcl << 'EOF'
# Security Team Policy
# This policy grants access to security-related secrets and operations

# Security secrets - full access
path "secret/security/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# PKI secrets engine
path "pki/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Transit secrets engine
path "transit/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# SSL/TLS certificates
path "secret/certs/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/ssl/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
EOF

    vault policy write security-policy vault/policies/security-policy.hcl
    print_success "Security policy created"
}

# Create policy for application-specific access
create_app_policies() {
    print_status "Creating application-specific policies..."
    
    # Policy for web application
    cat > vault/policies/webapp-policy.hcl << 'EOF'
# Web Application Policy
# This policy grants access to web application secrets

# Web app secrets - read access
path "secret/apps/webapp/*" {
  capabilities = ["read", "list"]
}

# Database secrets for webapp
path "secret/db/webapp/*" {
  capabilities = ["read", "list"]
}

# API keys for webapp
path "secret/api/webapp/*" {
  capabilities = ["read", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
EOF

    vault policy write webapp-policy vault/policies/webapp-policy.hcl
    print_success "Web application policy created"
    
    # Policy for mobile application
    cat > vault/policies/mobileapp-policy.hcl << 'EOF'
# Mobile Application Policy
# This policy grants access to mobile application secrets

# Mobile app secrets - read access
path "secret/apps/mobileapp/*" {
  capabilities = ["read", "list"]
}

# API keys for mobile app
path "secret/api/mobileapp/*" {
  capabilities = ["read", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
EOF

    vault policy write mobileapp-policy vault/policies/mobileapp-policy.hcl
    print_success "Mobile application policy created"
}

# List all policies
list_policies() {
    print_status "Listing all policies..."
    
    echo
    echo "Available Policies:"
    echo "=================="
    vault policy list
    echo
}

# Test policy access
test_policy_access() {
    print_status "Testing policy access..."
    
    # Test admin policy
    print_status "Testing admin policy access..."
    if vault policy read admin-policy > /dev/null 2>&1; then
        print_success "Admin policy is accessible"
    else
        print_error "Admin policy is not accessible"
        return 1
    fi
    
    # Test developer policy
    print_status "Testing developer policy access..."
    if vault policy read developer-policy > /dev/null 2>&1; then
        print_success "Developer policy is accessible"
    else
        print_error "Developer policy is not accessible"
        return 1
    fi
    
    # Test operations policy
    print_status "Testing operations policy access..."
    if vault policy read operations-policy > /dev/null 2>&1; then
        print_success "Operations policy is accessible"
    else
        print_error "Operations policy is not accessible"
        return 1
    fi
    
    # Test readonly policy
    print_status "Testing readonly policy access..."
    if vault policy read readonly-policy > /dev/null 2>&1; then
        print_success "Readonly policy is accessible"
    else
        print_error "Readonly policy is not accessible"
        return 1
    fi
    
    print_success "All policy access tests passed"
}

# Display policy information
display_info() {
    print_success "Policy setup completed successfully!"
    echo
    echo "Policy Information:"
    echo "=================="
    echo "Admin Policy:      Full access to all Vault operations"
    echo "Developer Policy:  Access to development secrets"
    echo "Operations Policy: Access to operational secrets"
    echo "Readonly Policy:   Read-only access to public secrets"
    echo "DB Admin Policy:   Database-specific access"
    echo "Security Policy:   Security and PKI access"
    echo "WebApp Policy:     Web application secrets"
    echo "MobileApp Policy:  Mobile application secrets"
    echo
    echo "Policy Files:"
    echo "============="
    echo "vault/policies/admin-policy.hcl"
    echo "vault/policies/developer-policy.hcl"
    echo "vault/policies/operations-policy.hcl"
    echo "vault/policies/readonly-policy.hcl"
    echo "vault/policies/db-admin-policy.hcl"
    echo "vault/policies/security-policy.hcl"
    echo "vault/policies/webapp-policy.hcl"
    echo "vault/policies/mobileapp-policy.hcl"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Create secrets:       ./scripts/create-secrets.sh"
    echo "2. Test authentication:  ./scripts/test-auth.sh"
    echo "3. Setup monitoring:     ./scripts/setup-monitoring.sh"
    echo
    echo "Vault UI: http://localhost:8200"
    echo "Login with root token to view policies"
}

# Main execution
main() {
    echo "=========================================="
    echo "    Policy Setup Script"
    echo "=========================================="
    echo
    
    check_vault
    check_root_token
    load_admin_policy
    load_developer_policy
    load_operations_policy
    load_readonly_policy
    create_additional_policies
    create_app_policies
    list_policies
    test_policy_access
    display_info
}

# Run main function
main "$@"
