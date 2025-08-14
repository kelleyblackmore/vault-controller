#!/bin/bash

# Vault Controller - Podman Setup Script
# This script sets up the Vault Controller environment using Podman

set -e

echo "🚀 Setting up Vault Controller with Podman..."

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

# Check if Podman is installed
check_podman() {
    print_status "Checking Podman installation..."
    
    if ! command -v podman &> /dev/null; then
        print_error "Podman is not installed. Please install Podman first."
        echo "Installation instructions:"
        echo "  macOS: brew install podman"
        echo "  Ubuntu/Debian: sudo apt-get install -y podman"
        echo "  RHEL/CentOS/Fedora: sudo dnf install -y podman"
        exit 1
    fi
    
    PODMAN_VERSION=$(podman --version)
    print_success "Podman found: $PODMAN_VERSION"
}

# Check if podman-compose is available
check_podman_compose() {
    print_status "Checking podman-compose availability..."
    
    if command -v podman-compose &> /dev/null; then
        print_success "podman-compose found"
        PODMAN_COMPOSE_CMD="podman-compose"
    elif command -v docker-compose &> /dev/null; then
        print_warning "podman-compose not found, using docker-compose with Podman"
        PODMAN_COMPOSE_CMD="docker-compose"
    else
        print_error "Neither podman-compose nor docker-compose found"
        echo "Install podman-compose: pip install podman-compose"
        exit 1
    fi
}

# Initialize Podman machine (macOS/Windows)
init_podman_machine() {
    if [[ "$OSTYPE" == "darwin"* ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        print_status "Initializing Podman machine for macOS/Windows..."
        
        if ! podman machine list | grep -q "podman-machine-default"; then
            print_status "Creating Podman machine..."
            podman machine init
        fi
        
        if ! podman machine list | grep -q "Running"; then
            print_status "Starting Podman machine..."
            podman machine start
        fi
        
        print_success "Podman machine is ready"
    fi
}

# Create necessary directories
create_directories() {
    print_status "Creating necessary directories..."
    
    mkdir -p vault/data vault/logs
    mkdir -p ldap/data ldap/config
    mkdir -p monitoring/prometheus_data
    mkdir -p grafana_data
    
    print_success "Directories created"
}

# Set proper permissions
set_permissions() {
    print_status "Setting proper permissions..."
    
    # Set permissions for Vault data
    chmod 755 vault/data vault/logs
    chmod 755 ldap/data ldap/config
    
    # Set permissions for monitoring data
    chmod 755 monitoring/prometheus_data
    chmod 755 grafana_data
    
    print_success "Permissions set"
}

# Build LDAP image
build_ldap_image() {
    print_status "Building LDAP image..."
    
    if [ -f "ldap/Dockerfile" ]; then
        podman build -t vault-controller-ldap:latest ldap/
        print_success "LDAP image built successfully"
    else
        print_warning "LDAP Dockerfile not found, using default image"
    fi
}

# Start services
start_services() {
    print_status "Starting services with $PODMAN_COMPOSE_CMD..."
    
    # Stop any existing services
    $PODMAN_COMPOSE_CMD down --volumes --remove-orphans 2>/dev/null || true
    
    # Start services
    $PODMAN_COMPOSE_CMD up -d
    
    print_success "Services started"
}

# Wait for services to be ready
wait_for_services() {
    print_status "Waiting for services to be ready..."
    
    # Wait for Vault
    print_status "Waiting for Vault..."
    timeout=60
    while [ $timeout -gt 0 ]; do
        if curl -s http://localhost:8200/v1/sys/health >/dev/null 2>&1; then
            print_success "Vault is ready"
            break
        fi
        sleep 1
        timeout=$((timeout - 1))
    done
    
    if [ $timeout -eq 0 ]; then
        print_error "Vault failed to start within 60 seconds"
        exit 1
    fi
    
    # Wait for LDAP
    print_status "Waiting for LDAP..."
    timeout=30
    while [ $timeout -gt 0 ]; do
        if podman exec ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123 >/dev/null 2>&1; then
            print_success "LDAP is ready"
            break
        fi
        sleep 1
        timeout=$((timeout - 1))
    done
    
    if [ $timeout -eq 0 ]; then
        print_warning "LDAP may not be fully ready, but continuing..."
    fi
    
    print_success "All services are ready"
}

# Show service status
show_status() {
    print_status "Service Status:"
    echo ""
    
    echo "📦 Podman Containers:"
    podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    
    echo ""
    echo "🌐 Podman Pods:"
    podman pod ps
    
    echo ""
    echo "🔗 Service URLs:"
    echo "  Vault UI:        http://localhost:8200"
    echo "  LDAP Admin UI:   http://localhost:8080"
    echo "  Grafana:         http://localhost:3000 (admin/admin123)"
    echo "  Prometheus:      http://localhost:9090"
    
    echo ""
    print_success "Setup complete! You can now run the initialization scripts:"
    echo "  ./scripts/init-vault.sh"
    echo "  ./scripts/configure-ldap.sh"
    echo "  ./scripts/setup-policies.sh"
    echo "  ./scripts/create-secrets.sh"
    echo "  ./scripts/test-auth.sh"
}

# Main execution
main() {
    echo "=========================================="
    echo "  Vault Controller - Podman Setup"
    echo "=========================================="
    echo ""
    
    check_podman
    check_podman_compose
    init_podman_machine
    create_directories
    set_permissions
    build_ldap_image
    start_services
    wait_for_services
    show_status
}

# Run main function
main "$@"
