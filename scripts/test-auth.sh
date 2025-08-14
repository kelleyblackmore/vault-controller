#!/bin/bash

# Test Authentication Script for Vault
# This script tests LDAP authentication and RBAC policies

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

# Check if LDAP is running
check_ldap() {
    print_status "Checking LDAP server..."
    if ! docker-compose exec -T ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123 > /dev/null 2>&1; then
        print_error "LDAP server is not accessible. Please check the LDAP service."
        exit 1
    fi
    print_success "LDAP server is accessible"
}

# Test admin user authentication and access
test_admin_user() {
    print_status "Testing admin user authentication and access..."
    
    # Login as admin
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=admin password=admin123 > /dev/null 2>&1; then
        print_error "Admin user authentication failed"
        return 1
    fi
    
    print_success "Admin user authenticated successfully"
    
    # Test admin access to all paths
    print_status "Testing admin access to various paths..."
    
    # Test access to development secrets
    if vault kv get secret/dev/database/main > /dev/null 2>&1; then
        print_success "Admin can access development secrets"
    else
        print_error "Admin cannot access development secrets"
        return 1
    fi
    
    # Test access to production secrets
    if vault kv get secret/prod/database/main > /dev/null 2>&1; then
        print_success "Admin can access production secrets"
    else
        print_error "Admin cannot access production secrets"
        return 1
    fi
    
    # Test access to operations secrets
    if vault kv get secret/ops/monitoring/prometheus > /dev/null 2>&1; then
        print_success "Admin can access operations secrets"
    else
        print_error "Admin cannot access operations secrets"
        return 1
    fi
    
    # Test access to system paths
    if vault policy list > /dev/null 2>&1; then
        print_success "Admin can access system paths"
    else
        print_error "Admin cannot access system paths"
        return 1
    fi
    
    print_success "Admin user access tests passed"
}

# Test developer user authentication and access
test_developer_user() {
    print_status "Testing developer user authentication and access..."
    
    # Login as developer1
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=developer1 password=dev123 > /dev/null 2>&1; then
        print_error "Developer user authentication failed"
        return 1
    fi
    
    print_success "Developer user authenticated successfully"
    
    # Test developer access to development secrets
    print_status "Testing developer access to development secrets..."
    if vault kv get secret/dev/database/main > /dev/null 2>&1; then
        print_success "Developer can access development secrets"
    else
        print_error "Developer cannot access development secrets"
        return 1
    fi
    
    # Test developer can write to development secrets
    if vault kv put secret/dev/test/temp key="value" > /dev/null 2>&1; then
        print_success "Developer can write to development secrets"
        # Clean up
        vault kv delete secret/dev/test/temp > /dev/null 2>&1 || true
    else
        print_error "Developer cannot write to development secrets"
        return 1
    fi
    
    # Test developer read-only access to production secrets
    print_status "Testing developer read-only access to production secrets..."
    if vault kv get secret/prod/database/main > /dev/null 2>&1; then
        print_success "Developer can read production secrets"
    else
        print_error "Developer cannot read production secrets"
        return 1
    fi
    
    # Test developer cannot write to production secrets
    if ! vault kv put secret/prod/test/temp key="value" > /dev/null 2>&1; then
        print_success "Developer cannot write to production secrets (as expected)"
    else
        print_error "Developer can write to production secrets (should not be allowed)"
        vault kv delete secret/prod/test/temp > /dev/null 2>&1 || true
        return 1
    fi
    
    # Test developer cannot access operations secrets
    if ! vault kv get secret/ops/monitoring/prometheus > /dev/null 2>&1; then
        print_success "Developer cannot access operations secrets (as expected)"
    else
        print_error "Developer can access operations secrets (should not be allowed)"
        return 1
    fi
    
    print_success "Developer user access tests passed"
}

# Test operations user authentication and access
test_operations_user() {
    print_status "Testing operations user authentication and access..."
    
    # Login as ops1
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=ops1 password=ops123 > /dev/null 2>&1; then
        print_error "Operations user authentication failed"
        return 1
    fi
    
    print_success "Operations user authenticated successfully"
    
    # Test operations access to operations secrets
    print_status "Testing operations access to operations secrets..."
    if vault kv get secret/ops/monitoring/prometheus > /dev/null 2>&1; then
        print_success "Operations user can access operations secrets"
    else
        print_error "Operations user cannot access operations secrets"
        return 1
    fi
    
    # Test operations can write to operations secrets
    if vault kv put secret/ops/test/temp key="value" > /dev/null 2>&1; then
        print_success "Operations user can write to operations secrets"
        # Clean up
        vault kv delete secret/ops/test/temp > /dev/null 2>&1 || true
    else
        print_error "Operations user cannot write to operations secrets"
        return 1
    fi
    
    # Test operations access to infrastructure secrets
    if vault kv get secret/infra/ssl/wildcard > /dev/null 2>&1; then
        print_success "Operations user can access infrastructure secrets"
    else
        print_error "Operations user cannot access infrastructure secrets"
        return 1
    fi
    
    # Test operations read-only access to production secrets
    if vault kv get secret/prod/database/main > /dev/null 2>&1; then
        print_success "Operations user can read production secrets"
    else
        print_error "Operations user cannot read production secrets"
        return 1
    fi
    
    # Test operations cannot access development secrets
    if ! vault kv get secret/dev/database/main > /dev/null 2>&1; then
        print_success "Operations user cannot access development secrets (as expected)"
    else
        print_error "Operations user can access development secrets (should not be allowed)"
        return 1
    fi
    
    print_success "Operations user access tests passed"
}

# Test readonly user authentication and access
test_readonly_user() {
    print_status "Testing readonly user authentication and access..."
    
    # Login as readonly1
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=readonly1 password=readonly123 > /dev/null 2>&1; then
        print_error "Readonly user authentication failed"
        return 1
    fi
    
    print_success "Readonly user authenticated successfully"
    
    # Test readonly access to public secrets
    print_status "Testing readonly access to public secrets..."
    if vault kv get secret/public/info/app > /dev/null 2>&1; then
        print_success "Readonly user can access public secrets"
    else
        print_error "Readonly user cannot access public secrets"
        return 1
    fi
    
    # Test readonly cannot write to any secrets
    if ! vault kv put secret/public/test/temp key="value" > /dev/null 2>&1; then
        print_success "Readonly user cannot write to secrets (as expected)"
    else
        print_error "Readonly user can write to secrets (should not be allowed)"
        vault kv delete secret/public/test/temp > /dev/null 2>&1 || true
        return 1
    fi
    
    # Test readonly cannot access development secrets
    if ! vault kv get secret/dev/database/main > /dev/null 2>&1; then
        print_success "Readonly user cannot access development secrets (as expected)"
    else
        print_error "Readonly user can access development secrets (should not be allowed)"
        return 1
    fi
    
    # Test readonly cannot access production secrets
    if ! vault kv get secret/prod/database/main > /dev/null 2>&1; then
        print_success "Readonly user cannot access production secrets (as expected)"
    else
        print_error "Readonly user can access production secrets (should not be allowed)"
        return 1
    fi
    
    print_success "Readonly user access tests passed"
}

# Test token management
test_token_management() {
    print_status "Testing token management..."
    
    # Login as developer1
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=developer1 password=dev123 > /dev/null 2>&1; then
        print_error "Developer user authentication failed for token test"
        return 1
    fi
    
    # Test token lookup
    if vault token lookup > /dev/null 2>&1; then
        print_success "Token lookup works"
    else
        print_error "Token lookup failed"
        return 1
    fi
    
    # Test token renewal
    if vault token renew > /dev/null 2>&1; then
        print_success "Token renewal works"
    else
        print_error "Token renewal failed"
        return 1
    fi
    
    print_success "Token management tests passed"
}

# Test policy enforcement
test_policy_enforcement() {
    print_status "Testing policy enforcement..."
    
    # Login as developer1
    export VAULT_TOKEN=""
    if ! vault login -method=ldap username=developer1 password=dev123 > /dev/null 2>&1; then
        print_error "Developer user authentication failed for policy test"
        return 1
    fi
    
    # Test that developer cannot access admin paths
    if ! vault policy list > /dev/null 2>&1; then
        print_success "Developer cannot access admin paths (as expected)"
    else
        print_error "Developer can access admin paths (should not be allowed)"
        return 1
    fi
    
    # Test that developer cannot access auth paths
    if ! vault auth list > /dev/null 2>&1; then
        print_success "Developer cannot access auth paths (as expected)"
    else
        print_error "Developer can access auth paths (should not be allowed)"
        return 1
    fi
    
    print_success "Policy enforcement tests passed"
}

# Display test results
display_results() {
    print_success "All authentication and authorization tests completed successfully!"
    echo
    echo "Test Summary:"
    echo "============="
    echo "✓ Admin user authentication and full access"
    echo "✓ Developer user authentication and limited access"
    echo "✓ Operations user authentication and operational access"
    echo "✓ Readonly user authentication and minimal access"
    echo "✓ Token management and renewal"
    echo "✓ Policy enforcement and restrictions"
    echo
    echo "User Access Matrix:"
    echo "=================="
    echo "Admin:      Full access to all secrets and operations"
    echo "Developer:  Full access to dev secrets, read-only to prod"
    echo "Operations: Full access to ops/infra secrets, read-only to prod"
    echo "Readonly:   Read-only access to public secrets only"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Setup monitoring:     ./scripts/setup-monitoring.sh"
    echo "2. Create backup:        ./scripts/create-backup.sh"
    echo "3. Test secrets rotation: ./scripts/rotate-secrets.sh"
    echo
    echo "Vault UI: http://localhost:8200"
    echo "LDAP Admin UI: http://localhost:8080"
}

# Main execution
main() {
    echo "=========================================="
    echo "    Authentication Test Script"
    echo "=========================================="
    echo
    
    check_vault
    check_ldap
    test_admin_user
    test_developer_user
    test_operations_user
    test_readonly_user
    test_token_management
    test_policy_enforcement
    display_results
}

# Run main function
main "$@"
