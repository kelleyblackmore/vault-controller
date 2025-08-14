# Developer Policy - Access to development secrets and limited production access
# This policy grants developers access to development secrets and read-only access to production

# Development secrets - full access
path "secret/data/dev/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/metadata/dev/*" {
  capabilities = ["read", "list"]
}

path "secret/delete/dev/*" {
  capabilities = ["update"]
}

path "secret/destroy/dev/*" {
  capabilities = ["update"]
}

path "secret/undelete/dev/*" {
  capabilities = ["update"]
}

path "secret/development/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Production secrets - read-only access
path "secret/data/prod/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/prod/*" {
  capabilities = ["read", "list"]
}

path "secret/production/*" {
  capabilities = ["read", "list"]
}

# Application secrets - read access
path "secret/apps/*" {
  capabilities = ["read", "list"]
}

# Database secrets - read access for development databases
path "secret/db/dev/*" {
  capabilities = ["read", "list"]
}

path "secret/db/development/*" {
  capabilities = ["read", "list"]
}

# API keys - read access for development APIs
path "secret/api/dev/*" {
  capabilities = ["read", "list"]
}

# Infrastructure secrets - limited read access
path "secret/infra/dev/*" {
  capabilities = ["read", "list"]
}

# Monitoring and logging - read access
path "secret/monitoring/*" {
  capabilities = ["read", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# List permissions for root secret path
path "secret/metadata" {
  capabilities = ["list"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to sensitive paths
path "secret/admin/*" {
  capabilities = ["deny"]
}

path "secret/ops/*" {
  capabilities = ["deny"]
}

path "sys/*" {
  capabilities = ["deny"]
}

path "auth/*" {
  capabilities = ["deny"]
}
