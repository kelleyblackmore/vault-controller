# Vault Controller - Automated HashiCorp Vault with LDAP Integration

This project provides a fully automated HashiCorp Vault server setup with local LDAP integration, RBAC policies, and secrets management.

## Features

- **Automated Vault Server**: Complete Vault server setup with proper configuration
- **Local LDAP Server**: OpenLDAP server for user authentication and group management
- **RBAC Policies**: Role-based access control with different permission levels
- **Dual Secrets Engines**: Role-based secrets (`secret/`) and shared secrets (`shared/`)
- **Docker Compose**: Easy deployment and management
- **Automation Scripts**: Setup, initialization, and management scripts
- **Vault UI Navigation**: Proper list permissions for easy navigation

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Vault Server  │    │   LDAP Server   │    │   Management    │
│                 │    │                 │    │   Scripts       │
│ - Authentication│◄──►│ - User Directory│    │ - Setup         │
│ - Authorization │    │ - Group Mgmt    │    │ - Init          │
│ - Secrets Mgmt  │    │ - RBAC Groups   │    │ - Policies      │
│ - Dual Engines  │    │                 │    │ - Testing       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Quick Start

1. **Clone and setup**:
   ```bash
   git clone <repository>
   cd vault-controller
   ```

2. **Start services**:
   ```bash
   ./scripts/setup.sh
   ```

3. **Initialize Vault**:
   ```bash
   ./scripts/init-vault.sh
   ```

4. **Configure LDAP**:
   ```bash
   ./scripts/configure-ldap.sh
   ```

5. **Setup policies and secrets**:
   ```bash
   ./scripts/setup-policies.sh
   ./scripts/create-secrets.sh
   ```

6. **Test everything**:
   ```bash
   ./scripts/test-auth.sh
   ```

## Access Information

- **Vault UI:** http://localhost:8200
- **LDAP Admin UI:** http://localhost:8080
- **Grafana Dashboard:** http://localhost:3000 (admin/admin123)
- **Prometheus:** http://localhost:9090

## Directory Structure

```
vault-controller/
├── docker-compose.yml          # Main services orchestration
├── vault/                      # Vault configuration
│   ├── config.hcl             # Vault server configuration
│   ├── policies/              # RBAC policies
│   └── scripts/               # Vault management scripts
├── ldap/                      # LDAP server configuration
│   ├── Dockerfile             # LDAP server image
│   ├── config/                # LDAP configuration
│   └── data/                  # LDAP data directory
├── scripts/                   # Automation scripts
├── secrets/                   # Example secrets and templates
└── docs/                      # Documentation
```

## Secrets Engines

### 1. Role-Based Secrets Engine (`secret/`)
Organized by environment and team access:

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
├── api/           # API keys
├── public/        # Public information
└── docs/          # Documentation
```

### 2. Shared Secrets Engine (`shared/`)
Common secrets accessible by all users:

```
shared/
├── company/       # Company information
├── tools/         # Tool credentials (Jira, Confluence)
├── network/       # Network configuration
└── certificates/  # Shared certificates
```

## User Roles and Permissions

### Admin Role
- **Full access** to all Vault operations
- **Full access** to all secrets in both engines
- Can manage policies, auth methods, and secrets
- Can create and manage other users

### Developer Role
- **Full access** to development secrets (`secret/dev/*`)
- **Read-only access** to production secrets (`secret/prod/*`)
- **Read access** to shared secrets (`shared/*`)
- Can create/update development secrets
- Limited access to operational secrets

### Operations Role
- **Full access** to operational secrets (`secret/ops/*`)
- **Full access** to infrastructure secrets (`secret/infra/*`)
- **Read-only access** to production secrets (`secret/prod/*`)
- **Read access** to shared secrets (`shared/*`)
- Can manage monitoring and logging secrets

### Read-Only Role
- **Read-only access** to public secrets (`secret/public/*`)
- **Read access** to shared secrets (`shared/*`)
- No write or delete permissions
- Minimal access for monitoring and auditing

## Default Users

| Username | Password | Role | Description |
|----------|----------|------|-------------|
| admin | admin123 | Admin | Full system access |
| developer1 | dev123 | Developer | Development team member |
| developer2 | dev123 | Developer | Development team member |
| developer3 | dev123 | Developer | Development team member |
| ops1 | ops123 | Operations | Operations team member |
| readonly1 | readonly123 | Read-Only | Read-only access |

## Security Features

- **TLS Encryption**: All communications encrypted
- **Audit Logging**: Complete audit trail of all operations
- **Token Management**: Short-lived tokens with automatic rotation
- **Secrets Rotation**: Automated secrets rotation policies
- **Access Control**: Fine-grained RBAC policies
- **Dual Secrets Engines**: Separation of role-based and shared secrets

## Monitoring and Logging

- **Vault Metrics**: Prometheus metrics endpoint
- **Audit Logs**: JSON-formatted audit logs
- **Health Checks**: Automated health monitoring
- **Backup**: Automated backup of Vault data

## Troubleshooting

### Common Issues

1. **Vault UI Navigation**: All users can now see available paths without knowing full paths
2. **Shared Secrets**: All users have access to the `shared/` secrets engine
3. **Policy Updates**: Policies are automatically updated when scripts are run

### Health Checks

```bash
# Check Vault status
curl http://localhost:8200/v1/sys/health

# Check LDAP status
docker-compose exec ldap ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123

# Check all services
docker-compose ps
```

## Development

### Adding New Users

1. Add user to LDAP:
   ```bash
   docker-compose exec ldap ldapadd -x -D cn=admin,dc=vault,dc=local -w admin123 -f new-user.ldif
   ```

2. Add user to appropriate group in LDAP
3. User will automatically get correct policies based on group membership

### Adding New Secrets

```bash
# Role-based secrets
vault kv put secret/dev/new-app/config key="value"

# Shared secrets
vault kv put shared/tools/new-tool/api_key="new_key_123"
```

### Custom Policies

Create custom policies in `vault/policies/` and load them:

```bash
vault policy write custom-policy vault/policies/custom-policy.hcl
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

MIT License - see LICENSE file for details.
