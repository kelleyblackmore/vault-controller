# Vault Controller User Guide

This guide provides comprehensive instructions for using the automated HashiCorp Vault system with LDAP integration and RBAC policies.

## Table of Contents

1. [Quick Start](#quick-start)
2. [Architecture Overview](#architecture-overview)
3. [User Roles and Permissions](#user-roles-and-permissions)
4. [Authentication](#authentication)
5. [Secrets Management](#secrets-management)
6. [RBAC Policies](#rbac-policies)
7. [Monitoring and Logging](#monitoring-and-logging)
8. [Backup and Recovery](#backup-and-recovery)
9. [Troubleshooting](#troubleshooting)
10. [Security Best Practices](#security-best-practices)

## Quick Start

### Prerequisites

- Docker and Docker Compose installed
- At least 4GB RAM available
- Ports 8200, 389, 8080 available

### Initial Setup

1. **Clone and navigate to the project:**
   ```bash
   cd vault-controller
   ```

2. **Start all services:**
   ```bash
   ./scripts/setup.sh
   ```

3. **Initialize Vault:**
   ```bash
   ./scripts/init-vault.sh
   ```

4. **Configure LDAP integration:**
   ```bash
   ./scripts/configure-ldap.sh
   ```

5. **Setup RBAC policies:**
   ```bash
   ./scripts/setup-policies.sh
   ```

6. **Create secrets:**
   ```bash
   ./scripts/create-secrets.sh
   ```

7. **Test authentication:**
   ```bash
   ./scripts/test-auth.sh
   ```

### Access Information

- **Vault UI:** http://localhost:8200
- **LDAP Admin UI:** http://localhost:8080
- **Grafana Dashboard:** http://localhost:3000 (admin/admin123)
- **Prometheus:** http://localhost:9090

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Vault Server  │    │   LDAP Server   │    │   Monitoring    │
│                 │    │                 │    │   Stack         │
│ - Authentication│◄──►│ - User Directory│    │ - Prometheus    │
│ - Authorization │    │ - Group Mgmt    │    │ - Grafana       │
│ - Secrets Mgmt  │    │ - RBAC Groups   │    │ - Alerting      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Components

1. **Vault Server:** Core secrets management and authentication
2. **LDAP Server:** User directory and group management
3. **phpLDAPadmin:** Web-based LDAP administration
4. **Prometheus:** Metrics collection and storage
5. **Grafana:** Metrics visualization and dashboards

## User Roles and Permissions

### Admin Role
- **Full access** to all Vault operations
- Can manage policies, auth methods, and secrets
- Can create and manage other users
- Access to system administration functions

### Developer Role
- **Full access** to development secrets (`secret/dev/*`)
- **Read-only access** to production secrets (`secret/prod/*`)
- Can create/update development secrets
- Limited access to operational secrets

### Operations Role
- **Full access** to operational secrets (`secret/ops/*`)
- **Full access** to infrastructure secrets (`secret/infra/*`)
- **Read-only access** to production secrets (`secret/prod/*`)
- Can manage monitoring and logging secrets

### Read-Only Role
- **Read-only access** to public secrets (`secret/public/*`)
- No write or delete permissions
- Minimal access for monitoring and auditing

## Authentication

### LDAP Authentication

Users authenticate using their LDAP credentials:

```bash
# Login with LDAP
vault login -method=ldap username=developer1 password=dev123
```

### Available Users

| Username | Password | Role | Description |
|----------|----------|------|-------------|
| admin | admin123 | Admin | Full system access |
| developer1 | dev123 | Developer | Development team member |
| developer2 | dev123 | Developer | Development team member |
| developer3 | dev123 | Developer | Development team member |
| ops1 | ops123 | Operations | Operations team member |
| readonly1 | readonly123 | Read-Only | Read-only access |

### Token Management

- Tokens are automatically created upon successful LDAP authentication
- Default TTL: 1 hour
- Maximum TTL: 24 hours
- Tokens can be renewed before expiration

```bash
# Check token information
vault token lookup

# Renew token
vault token renew
```

## Secrets Management

### Secret Structure

```
secret/
├── dev/           # Development environment
│   ├── database/  # Development databases
│   ├── api/       # Development APIs
│   └── apps/      # Development applications
├── prod/          # Production environment
│   ├── database/  # Production databases
│   ├── api/       # Production APIs
│   └── apps/      # Production applications
├── ops/           # Operations
│   ├── monitoring/ # Monitoring tools
│   ├── logging/   # Logging systems
│   └── backup/    # Backup systems
├── infra/         # Infrastructure
│   ├── ssl/       # SSL certificates
│   ├── network/   # Network configuration
│   └── aws/       # Cloud provider secrets
├── security/      # Security
│   ├── encryption/ # Encryption keys
│   ├── auth/      # Authentication secrets
│   └── firewall/  # Firewall configuration
├── apps/          # Application-specific
│   ├── webapp/    # Web application
│   └── mobileapp/ # Mobile application
├── api/           # API keys
├── public/        # Public information
└── docs/          # Documentation
```

### Working with Secrets

#### Reading Secrets

```bash
# Read a secret
vault kv get secret/dev/database/main

# Read specific fields
vault kv get -field=password secret/dev/database/main

# List secrets in a path
vault kv list secret/dev/
```

#### Writing Secrets

```bash
# Create/update a secret
vault kv put secret/dev/database/newdb \
    username="newuser" \
    password="newpass" \
    host="localhost" \
    port="5432"

# Update existing secret
vault kv patch secret/dev/database/main \
    password="updated_password"
```

#### Deleting Secrets

```bash
# Delete a secret
vault kv delete secret/dev/database/olddb

# Delete a specific version
vault kv delete -versions=1 secret/dev/database/main
```

### Secret Versioning

Vault KV v2 supports secret versioning:

```bash
# List versions
vault kv metadata secret/dev/database/main

# Read specific version
vault kv get -version=1 secret/dev/database/main

# Rollback to previous version
vault kv rollback -version=1 secret/dev/database/main
```

## RBAC Policies

### Policy Structure

Policies are written in HashiCorp Configuration Language (HCL) and define access control rules.

#### Example Policy

```hcl
# Developer Policy
path "secret/dev/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/prod/*" {
  capabilities = ["read", "list"]
}

path "sys/health" {
  capabilities = ["read"]
}
```

### Available Policies

1. **admin-policy:** Full system access
2. **developer-policy:** Development secrets access
3. **operations-policy:** Operations and infrastructure access
4. **readonly-policy:** Read-only access to public secrets
5. **db-admin-policy:** Database-specific access
6. **security-policy:** Security and PKI access
7. **webapp-policy:** Web application secrets
8. **mobileapp-policy:** Mobile application secrets

### Policy Capabilities

- **create:** Create new secrets
- **read:** Read existing secrets
- **update:** Update existing secrets
- **delete:** Delete secrets
- **list:** List secrets in a path
- **sudo:** Administrative operations
- **deny:** Explicitly deny access

## Monitoring and Logging

### Metrics

Vault exposes Prometheus metrics at `/v1/sys/metrics`:

```bash
# View metrics
curl http://localhost:8200/v1/sys/metrics?format=prometheus
```

### Key Metrics

- **vault.core.unsealed:** Vault seal status
- **vault.core.handle_login_request:** Authentication attempts
- **vault.core.handle_request:** API requests
- **vault.expire.num_leases:** Active leases
- **vault.token.lookup:** Token operations

### Audit Logging

Audit logs are written to `/vault/logs/audit.log`:

```bash
# View audit logs
tail -f vault/logs/audit.log
```

### Grafana Dashboards

Access Grafana at http://localhost:3000:
- **Username:** admin
- **Password:** admin123

Pre-configured dashboards:
- Vault Overview
- Authentication Metrics
- Secrets Access Patterns
- System Health

## Backup and Recovery

### Manual Backup

```bash
# Backup Vault data
docker-compose exec vault vault operator raft snapshot save /vault/data/backup.snap

# Backup LDAP data
docker-compose exec ldap slapcat -n 0 > ldap_backup.ldif
```

### Automated Backup

```bash
# Create backup script
./scripts/create-backup.sh
```

### Recovery

```bash
# Restore Vault from snapshot
docker-compose exec vault vault operator raft snapshot restore /vault/data/backup.snap

# Restore LDAP data
docker-compose exec ldap slapadd -n 0 < ldap_backup.ldif
```

## Troubleshooting

### Common Issues

#### Vault Not Starting

```bash
# Check Vault logs
docker-compose logs vault

# Check Vault status
curl http://localhost:8200/v1/sys/health
```

#### LDAP Authentication Failing

```bash
# Test LDAP connection
docker-compose exec ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123

# Check LDAP logs
docker-compose logs ldap
```

#### Permission Denied

```bash
# Check user policies
vault policy read developer-policy

# Check user group membership
vault read auth/ldap/groups/developers
```

### Health Checks

```bash
# Vault health
curl http://localhost:8200/v1/sys/health

# LDAP health
docker-compose exec ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123

# Service status
docker-compose ps
```

### Log Locations

- **Vault logs:** `vault/logs/`
- **LDAP logs:** `docker-compose logs ldap`
- **Audit logs:** `vault/logs/audit.log`
- **System logs:** `docker-compose logs`

## Security Best Practices

### 1. Access Control

- Use least privilege principle
- Regularly review and update policies
- Implement role-based access control
- Use short-lived tokens

### 2. Secrets Management

- Rotate secrets regularly
- Use strong, unique passwords
- Encrypt sensitive data
- Implement secrets versioning

### 3. Monitoring

- Enable audit logging
- Monitor access patterns
- Set up alerts for suspicious activity
- Regular security reviews

### 4. Backup and Recovery

- Regular automated backups
- Test recovery procedures
- Secure backup storage
- Document recovery processes

### 5. Network Security

- Use TLS encryption in production
- Implement network segmentation
- Regular security updates
- Access control lists

### 6. Authentication

- Strong password policies
- Multi-factor authentication (when possible)
- Regular user access reviews
- Account lockout policies

## Advanced Usage

### Custom Policies

Create custom policies for specific use cases:

```hcl
# Custom application policy
path "secret/apps/myapp/*" {
  capabilities = ["read", "list"]
}

path "secret/db/myapp/*" {
  capabilities = ["read", "list"]
}
```

### Secrets Rotation

Implement automated secrets rotation:

```bash
# Rotate database password
vault kv put secret/prod/database/main \
    password="$(openssl rand -base64 32)"
```

### Integration Examples

#### Application Integration

```python
import hvac

client = hvac.Client(url='http://localhost:8200')
client.auth.ldap.login(username='app_user', password='app_pass')

# Read secret
secret = client.secrets.kv.v2.read_secret_version(
    path='dev/database/main'
)
```

#### CI/CD Integration

```yaml
# GitHub Actions example
- name: Get Vault Secret
  run: |
    vault login -method=ldap username=${{ secrets.VAULT_USER }} password=${{ secrets.VAULT_PASS }}
    export DB_PASSWORD=$(vault kv get -field=password secret/prod/database/main)
```

## Support and Resources

### Documentation

- [HashiCorp Vault Documentation](https://www.vaultproject.io/docs)
- [OpenLDAP Documentation](https://www.openldap.org/doc/)
- [Prometheus Documentation](https://prometheus.io/docs/)

### Community

- [Vault Community](https://discuss.hashicorp.com/c/vault)
- [OpenLDAP Community](https://www.openldap.org/lists/)

### Security

- [Vault Security](https://www.vaultproject.io/docs/security)
- [Security Advisories](https://www.hashicorp.com/security)

---

For additional support, contact the Vault team at admin@vault.local
