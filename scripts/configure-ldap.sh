#!/bin/bash

# LDAP Configuration Script for Vault
# This script configures LDAP authentication in Vault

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
    
    # Set Vault address
    export VAULT_ADDR="http://localhost:8200"
    root_token=$(cat vault/root_token.txt)
    export VAULT_TOKEN="$root_token"
    
    # Test token
    if ! vault token lookup > /dev/null 2>&1; then
        print_error "Invalid root token. Please check vault/root_token.txt"
        exit 1
    fi
    
    print_success "Root token is valid"
}

# Check if LDAP is running
check_ldap() {
    print_status "Checking LDAP server..."
    if ! docker-compose exec -T ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123 > /dev/null 2>&1; then
        print_error "LDAP server is not accessible. Please check the LDAP service."
        exit 1
    fi
    print_success "LDAP server is accessible"
}

# Enable LDAP auth method
enable_ldap_auth() {
    print_status "Enabling LDAP authentication method..."
    
    vault auth enable ldap
    print_success "LDAP authentication enabled"
}

# Configure LDAP connection
configure_ldap_connection() {
    print_status "Configuring LDAP connection..."
    
    vault write auth/ldap/config \
        url="ldap://ldap:389" \
        userattr="uid" \
        userdn="ou=users,dc=vault,dc=local" \
        groupdn="ou=groups,dc=vault,dc=local" \
        groupattr="cn" \
        groupfilter="(&(objectClass=groupOfNames)(member={{.UserDN}}))" \
        binddn="cn=admin,dc=vault,dc=local" \
        bindpass="admin123" \
        starttls=false \
        insecure_tls=true
    
    print_success "LDAP connection configured"
}

# Create LDAP groups
create_ldap_groups() {
    print_status "Creating LDAP groups in Vault..."
    
    # Create admin group
    vault write auth/ldap/groups/admins \
        policies=admin-policy
    
    # Create developers group
    vault write auth/ldap/groups/developers \
        policies=developer-policy
    
    # Create operations group
    vault write auth/ldap/groups/operations \
        policies=operations-policy
    
    # Create readonly group
    vault write auth/ldap/groups/readonly \
        policies=readonly-policy
    
    print_success "LDAP groups created"
}

# Test LDAP authentication
test_ldap_auth() {
    print_status "Testing LDAP authentication..."
    
    # Test admin user
    print_status "Testing admin user..."
    if vault login -method=ldap username=admin password=admin123 > /dev/null 2>&1; then
        print_success "Admin user authentication successful"
    else
        print_error "Admin user authentication failed"
        return 1
    fi
    
    # Test developer user
    print_status "Testing developer user..."
    if vault login -method=ldap username=developer1 password=dev123 > /dev/null 2>&1; then
        print_success "Developer user authentication successful"
    else
        print_error "Developer user authentication failed"
        return 1
    fi
    
    # Test operations user
    print_status "Testing operations user..."
    if vault login -method=ldap username=ops1 password=ops123 > /dev/null 2>&1; then
        print_success "Operations user authentication successful"
    else
        print_error "Operations user authentication failed"
        return 1
    fi
    
    # Test readonly user
    print_status "Testing readonly user..."
    if vault login -method=ldap username=readonly1 password=readonly123 > /dev/null 2>&1; then
        print_success "Readonly user authentication successful"
    else
        print_error "Readonly user authentication failed"
        return 1
    fi
    
    # Login back as root
    export VAULT_TOKEN=$(cat vault/root_token.txt)
    print_success "All LDAP authentication tests passed"
}

# Create additional LDAP users (optional)
create_additional_users() {
    print_status "Creating additional LDAP users..."
    
    # Create additional developer
    cat << EOF | docker-compose exec -T ldap ldapadd -x -D cn=admin,dc=vault,dc=local -w admin123
dn: cn=developer3,ou=users,dc=vault,dc=local
objectClass: inetOrgPerson
cn: developer3
sn: Developer
uid: developer3
userPassword: dev123
mail: developer3@vault.local
description: Development User 3
EOF

    # Add to developers group
    cat << EOF | docker-compose exec -T ldap ldapmodify -x -D cn=admin,dc=vault,dc=local -w admin123
dn: cn=developers,ou=groups,dc=vault,dc=local
changetype: modify
add: member
member: cn=developer3,ou=users,dc=vault,dc=local
EOF

    print_success "Additional users created"
}

# Display LDAP configuration information
display_info() {
    print_success "LDAP configuration completed successfully!"
    echo
    echo "LDAP Configuration:"
    echo "==================="
    echo "LDAP Server:        ldap://localhost:389"
    echo "Base DN:           dc=vault,dc=local"
    echo "Admin DN:          cn=admin,dc=vault,dc=local"
    echo "Admin Password:    admin123"
    echo
    echo "Available Users:"
    echo "================"
    echo "Admin:      admin/admin123"
    echo "Developer1: developer1/dev123"
    echo "Developer2: developer2/dev123"
    echo "Developer3: developer3/dev123"
    echo "Ops1:       ops1/ops123"
    echo "ReadOnly1:  readonly1/readonly123"
    echo
    echo "User Groups:"
    echo "============"
    echo "admins:     Full access to all Vault operations"
    echo "developers: Access to development secrets"
    echo "operations: Access to operational secrets"
    echo "readonly:   Read-only access to public secrets"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Setup policies:       ./scripts/setup-policies.sh"
    echo "2. Create secrets:       ./scripts/create-secrets.sh"
    echo "3. Test authentication:  ./scripts/test-auth.sh"
    echo
    echo "LDAP Admin UI: http://localhost:8080"
    echo "Vault UI:      http://localhost:8200"
}

# Main execution
main() {
    echo "=========================================="
    echo "    LDAP Configuration Script"
    echo "=========================================="
    echo
    
    check_vault
    check_root_token
    check_ldap
    enable_ldap_auth
    configure_ldap_connection
    create_ldap_groups
    test_ldap_auth
    create_additional_users
    display_info
}

# Run main function
main "$@"
