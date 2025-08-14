#!/bin/bash

# Secrets Creation Script for Vault
# This script creates various types of secrets for different environments and applications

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

# Create development secrets
create_dev_secrets() {
    print_status "Creating development secrets..."
    
    # Development database secrets
    vault kv put secret/dev/database/main \
        username="dev_user" \
        password="dev_password_123" \
        host="localhost" \
        port="5432" \
        database="dev_db" \
        ssl_mode="disable"
    
    vault kv put secret/dev/database/redis \
        host="localhost" \
        port="6379" \
        password="dev_redis_pass" \
        database="0"
    
    # Development API secrets
    vault kv put secret/dev/api/external \
        api_key="dev_external_api_key_123" \
        api_secret="dev_external_api_secret_456" \
        endpoint="https://api-dev.example.com" \
        timeout="30"
    
    vault kv put secret/dev/api/internal \
        api_key="dev_internal_api_key_789" \
        api_secret="dev_internal_api_secret_012" \
        endpoint="https://internal-dev.example.com" \
        timeout="15"
    
    # Development application secrets
    vault kv put secret/dev/apps/webapp \
        session_secret="dev_session_secret_123" \
        jwt_secret="dev_jwt_secret_456" \
        encryption_key="dev_encryption_key_789" \
        debug="true" \
        log_level="debug"
    
    vault kv put secret/dev/apps/mobileapp \
        push_notification_key="dev_push_key_123" \
        analytics_key="dev_analytics_key_456" \
        crash_reporting_key="dev_crash_key_789" \
        environment="development"
    
    print_success "Development secrets created"
}

# Create production secrets
create_prod_secrets() {
    print_status "Creating production secrets..."
    
    # Production database secrets
    vault kv put secret/prod/database/main \
        username="prod_user" \
        password="prod_password_secure_123" \
        host="prod-db-cluster.example.com" \
        port="5432" \
        database="prod_db" \
        ssl_mode="require" \
        connection_pool="20"
    
    vault kv put secret/prod/database/redis \
        host="prod-redis-cluster.example.com" \
        port="6379" \
        password="prod_redis_secure_pass_456" \
        database="0" \
        sentinel_master="mymaster"
    
    # Production API secrets
    vault kv put secret/prod/api/external \
        api_key="prod_external_api_key_secure_789" \
        api_secret="prod_external_api_secret_secure_012" \
        endpoint="https://api.example.com" \
        timeout="60" \
        retry_attempts="3"
    
    vault kv put secret/prod/api/internal \
        api_key="prod_internal_api_key_secure_345" \
        api_secret="prod_internal_api_secret_secure_678" \
        endpoint="https://internal.example.com" \
        timeout="30" \
        retry_attempts="2"
    
    # Production application secrets
    vault kv put secret/prod/apps/webapp \
        session_secret="prod_session_secret_secure_901" \
        jwt_secret="prod_jwt_secret_secure_234" \
        encryption_key="prod_encryption_key_secure_567" \
        debug="false" \
        log_level="info" \
        rate_limit="1000"
    
    vault kv put secret/prod/apps/mobileapp \
        push_notification_key="prod_push_key_secure_890" \
        analytics_key="prod_analytics_key_secure_123" \
        crash_reporting_key="prod_crash_key_secure_456" \
        environment="production" \
        app_store_key="prod_app_store_key_789"
    
    print_success "Production secrets created"
}

# Create operations secrets
create_ops_secrets() {
    print_status "Creating operations secrets..."
    
    # Monitoring secrets
    vault kv put secret/ops/monitoring/prometheus \
        api_key="prometheus_api_key_123" \
        endpoint="https://prometheus.example.com" \
        retention_days="30" \
        alert_manager_url="https://alertmanager.example.com"
    
    vault kv put secret/ops/monitoring/grafana \
        admin_password="grafana_admin_secure_456" \
        api_key="grafana_api_key_789" \
        endpoint="https://grafana.example.com" \
        database_url="postgresql://grafana:password@localhost:5432/grafana"
    
    vault kv put secret/ops/monitoring/elasticsearch \
        username="elastic" \
        password="elastic_secure_pass_012" \
        endpoint="https://elasticsearch.example.com" \
        index_prefix="logs"
    
    # Logging secrets
    vault kv put secret/ops/logging/fluentd \
        api_key="fluentd_api_key_345" \
        endpoint="https://fluentd.example.com" \
        buffer_size="256m" \
        flush_interval="5s"
    
    vault kv put secret/ops/logging/syslog \
        server="syslog.example.com" \
        port="514" \
        protocol="udp" \
        facility="local0"
    
    # Backup secrets
    vault kv put secret/ops/backup/s3 \
        access_key="backup_s3_access_key_678" \
        secret_key="backup_s3_secret_key_901" \
        bucket="vault-backups" \
        region="us-east-1" \
        retention_days="90"
    
    vault kv put secret/ops/backup/database \
        username="backup_user" \
        password="backup_secure_pass_234" \
        host="backup-db.example.com" \
        port="5432" \
        database="backup_db"
    
    print_success "Operations secrets created"
}

# Create infrastructure secrets
create_infra_secrets() {
    print_status "Creating infrastructure secrets..."
    
    # SSL/TLS certificates
    vault kv put secret/infra/ssl/wildcard \
        private_key="-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC..." \
        certificate="-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAKoK..." \
        ca_bundle="-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAKoK..." \
        expiry_date="2024-12-31"
    
    vault kv put secret/infra/ssl/internal \
        private_key="-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC..." \
        certificate="-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAKoK..." \
        ca_bundle="-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAKoK..." \
        expiry_date="2024-12-31"
    
    # Network secrets
    vault kv put secret/infra/network/vpn \
        username="vpn_user" \
        password="vpn_secure_pass_567" \
        server="vpn.example.com" \
        port="1194" \
        protocol="udp"
    
    vault kv put secret/infra/network/load_balancer \
        username="lb_admin" \
        password="lb_secure_pass_890" \
        endpoint="https://lb.example.com" \
        api_version="v2"
    
    # Cloud provider secrets
    vault kv put secret/infra/aws/main \
        access_key="aws_access_key_123" \
        secret_key="aws_secret_key_456" \
        region="us-east-1" \
        account_id="123456789012"
    
    vault kv put secret/infra/aws/backup \
        access_key="aws_backup_access_key_789" \
        secret_key="aws_backup_secret_key_012" \
        region="us-west-2" \
        account_id="123456789012"
    
    print_success "Infrastructure secrets created"
}

# Create security secrets
create_security_secrets() {
    print_status "Creating security secrets..."
    
    # Encryption keys
    vault kv put secret/security/encryption/aes \
        key="aes_encryption_key_1234567890123456" \
        algorithm="AES-256-GCM" \
        key_id="aes-key-001"
    
    vault kv put secret/security/encryption/rsa \
        private_key="-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC..." \
        public_key="-----BEGIN PUBLIC KEY-----\nMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA..." \
        key_id="rsa-key-001"
    
    # Authentication secrets
    vault kv put secret/security/auth/oauth \
        client_id="oauth_client_id_123" \
        client_secret="oauth_client_secret_456" \
        redirect_uri="https://app.example.com/callback" \
        provider="google"
    
    vault kv put secret/security/auth/saml \
        entity_id="https://app.example.com" \
        sso_url="https://idp.example.com/sso" \
        certificate="-----BEGIN CERTIFICATE-----\nMIIDXTCCAkWgAwIBAgIJAKoK..." \
        private_key="-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC..."
    
    # Firewall secrets
    vault kv put secret/security/firewall/main \
        admin_username="fw_admin" \
        admin_password="fw_secure_pass_789" \
        management_ip="192.168.1.1" \
        ssh_port="22"
    
    print_success "Security secrets created"
}

# Create application-specific secrets
create_app_secrets() {
    print_status "Creating application-specific secrets..."
    
    # Web application secrets
    vault kv put secret/apps/webapp/config \
        database_url="postgresql://webapp:password@localhost:5432/webapp" \
        redis_url="redis://localhost:6379/0" \
        session_secret="webapp_session_secret_123" \
        environment="development"
    
    vault kv put secret/apps/webapp/features \
        enable_analytics="true" \
        enable_notifications="true" \
        enable_debug="true" \
        maintenance_mode="false"
    
    # Mobile application secrets
    vault kv put secret/apps/mobileapp/config \
        api_endpoint="https://api.example.com" \
        push_endpoint="https://push.example.com" \
        analytics_key="mobile_analytics_key_456" \
        environment="development"
    
    vault kv put secret/apps/mobileapp/features \
        enable_push="true" \
        enable_location="true" \
        enable_camera="true" \
        enable_biometrics="false"
    
    # API secrets
    vault kv put secret/api/webapp/keys \
        public_key="webapp_public_key_789" \
        private_key="webapp_private_key_012" \
        api_version="v1" \
        rate_limit="1000"
    
    vault kv put secret/api/mobileapp/keys \
        public_key="mobileapp_public_key_345" \
        private_key="mobileapp_private_key_678" \
        api_version="v1" \
        rate_limit="500"
    
    print_success "Application-specific secrets created"
}

# Create public information secrets
create_public_secrets() {
    print_status "Creating public information secrets..."
    
    # Public application info
    vault kv put secret/public/info/app \
        name="Vault Controller" \
        version="1.0.0" \
        description="Automated HashiCorp Vault with LDAP Integration" \
        author="Vault Team" \
        license="MIT"
    
    vault kv put secret/public/info/contact \
        email="admin@vault.local" \
        website="https://vault.local" \
        support="support@vault.local"
    
    # Documentation secrets
    vault kv put secret/docs/api/reference \
        base_url="https://api.example.com" \
        version="v1" \
        documentation_url="https://docs.example.com/api"
    
    vault kv put secret/docs/user/guide \
        guide_url="https://docs.example.com/user-guide" \
        faq_url="https://docs.example.com/faq" \
        support_url="https://support.example.com"
    
    print_success "Public information secrets created"
}

# List all secrets
list_secrets() {
    print_status "Listing all secrets..."
    
    echo
    echo "Secret Paths:"
    echo "============="
    vault kv list secret/
    echo
}

# Test secret access
test_secret_access() {
    print_status "Testing secret access..."
    
    # Test development secret
    print_status "Testing development secret access..."
    if vault kv get secret/dev/database/main > /dev/null 2>&1; then
        print_success "Development secrets are accessible"
    else
        print_error "Development secrets are not accessible"
        return 1
    fi
    
    # Test production secret
    print_status "Testing production secret access..."
    if vault kv get secret/prod/database/main > /dev/null 2>&1; then
        print_success "Production secrets are accessible"
    else
        print_error "Production secrets are not accessible"
        return 1
    fi
    
    # Test operations secret
    print_status "Testing operations secret access..."
    if vault kv get secret/ops/monitoring/prometheus > /dev/null 2>&1; then
        print_success "Operations secrets are accessible"
    else
        print_error "Operations secrets are not accessible"
        return 1
    fi
    
    print_success "All secret access tests passed"
}

# Display secrets information
display_info() {
    print_success "Secrets creation completed successfully!"
    echo
    echo "Secrets Created:"
    echo "================"
    echo "Development:   Database, API, Application secrets"
    echo "Production:    Database, API, Application secrets"
    echo "Operations:    Monitoring, Logging, Backup secrets"
    echo "Infrastructure: SSL/TLS, Network, Cloud secrets"
    echo "Security:      Encryption, Authentication, Firewall secrets"
    echo "Applications:  WebApp, MobileApp, API secrets"
    echo "Public:        Information, Documentation secrets"
    echo
    echo "Secret Structure:"
    echo "================="
    echo "secret/dev/*      - Development environment secrets"
    echo "secret/prod/*     - Production environment secrets"
    echo "secret/ops/*      - Operations and monitoring secrets"
    echo "secret/infra/*    - Infrastructure secrets"
    echo "secret/security/* - Security and encryption secrets"
    echo "secret/apps/*     - Application-specific secrets"
    echo "secret/api/*      - API keys and configuration"
    echo "secret/public/*   - Public information"
    echo "secret/docs/*     - Documentation secrets"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Test authentication:  ./scripts/test-auth.sh"
    echo "2. Setup monitoring:     ./scripts/setup-monitoring.sh"
    echo "3. Create backup:        ./scripts/create-backup.sh"
    echo
    echo "Vault UI: http://localhost:8200"
    echo "Login with root token to view secrets"
}

# Main execution
main() {
    echo "=========================================="
    echo "    Secrets Creation Script"
    echo "=========================================="
    echo
    
    check_vault
    check_root_token
    create_dev_secrets
    create_prod_secrets
    create_ops_secrets
    create_infra_secrets
    create_security_secrets
    create_app_secrets
    create_public_secrets
    list_secrets
    test_secret_access
    display_info
}

# Run main function
main "$@"
