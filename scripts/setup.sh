#!/bin/bash

# Vault Controller Setup Script
# This script sets up the complete Vault and LDAP environment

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

# Check if Docker is running
check_docker() {
    print_status "Checking Docker..."
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    print_success "Docker is running"
}

# Create necessary directories
create_directories() {
    print_status "Creating necessary directories..."
    
    mkdir -p vault/data
    mkdir -p vault/logs
    mkdir -p vault/scripts
    mkdir -p ldap/data
    mkdir -p ldap/config
    mkdir -p ldap/ssl
    mkdir -p secrets
    mkdir -p monitoring
    
    print_success "Directories created"
}

# Set proper permissions
set_permissions() {
    print_status "Setting proper permissions..."
    
    # Set permissions for Vault data directory
    chmod 700 vault/data
    chmod 700 vault/logs
    
    # Set permissions for LDAP data directory
    chmod 755 ldap/data
    chmod 755 ldap/config
    
    print_success "Permissions set"
}

# Build and start services
start_services() {
    print_status "Starting services..."
    
    # Build LDAP image
    print_status "Building LDAP image..."
    docker-compose build ldap
    
    # Start all services
    print_status "Starting all services..."
    docker-compose up -d
    
    print_success "Services started"
}

# Wait for services to be ready
wait_for_services() {
    print_status "Waiting for services to be ready..."
    
    # Wait for LDAP
    print_status "Waiting for LDAP server..."
    timeout=60
    while [ $timeout -gt 0 ]; do
        if docker-compose exec -T ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123 > /dev/null 2>&1; then
            print_success "LDAP server is ready"
            break
        fi
        sleep 2
        timeout=$((timeout - 2))
    done
    
    if [ $timeout -le 0 ]; then
        print_error "LDAP server failed to start within 60 seconds"
        exit 1
    fi
    
    # Wait for Vault
    print_status "Waiting for Vault server..."
    timeout=60
    while [ $timeout -gt 0 ]; do
        if curl -s http://localhost:8200/v1/sys/health > /dev/null 2>&1; then
            print_success "Vault server is ready"
            break
        fi
        sleep 2
        timeout=$((timeout - 2))
    done
    
    if [ $timeout -le 0 ]; then
        print_error "Vault server failed to start within 60 seconds"
        exit 1
    fi
}

# Display service information
display_info() {
    print_success "Setup completed successfully!"
    echo
    echo "Service Information:"
    echo "==================="
    echo "Vault Server:     http://localhost:8200"
    echo "LDAP Server:      ldap://localhost:389"
    echo "LDAP Admin UI:    http://localhost:8080"
    echo "                  Username: cn=admin,dc=vault,dc=local"
    echo "                  Password: admin123"
    echo
    echo "Next Steps:"
    echo "==========="
    echo "1. Initialize Vault:     ./scripts/init-vault.sh"
    echo "2. Configure LDAP:       ./scripts/configure-ldap.sh"
    echo "3. Setup policies:       ./scripts/setup-policies.sh"
    echo "4. Create secrets:       ./scripts/create-secrets.sh"
    echo
    echo "Default Users:"
    echo "=============="
    echo "Admin:      admin/admin123"
    echo "Developer1: developer1/dev123"
    echo "Developer2: developer2/dev123"
    echo "Ops1:       ops1/ops123"
    echo "ReadOnly1:  readonly1/readonly123"
}

# Main execution
main() {
    echo "=========================================="
    echo "    Vault Controller Setup Script"
    echo "=========================================="
    echo
    
    check_docker
    create_directories
    set_permissions
    start_services
    wait_for_services
    display_info
}

# Run main function
main "$@"
