# Operations Policy - Access to operational secrets and infrastructure management
# This policy grants operations team access to monitoring, logging, and infrastructure secrets

# Operations secrets - full access
path "secret/data/ops/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/metadata/ops/*" {
  capabilities = ["read", "list"]
}

path "secret/delete/ops/*" {
  capabilities = ["update"]
}

path "secret/destroy/ops/*" {
  capabilities = ["update"]
}

path "secret/undelete/ops/*" {
  capabilities = ["update"]
}

path "secret/operations/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Infrastructure secrets - full access
path "secret/data/infra/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/metadata/infra/*" {
  capabilities = ["read", "list"]
}

path "secret/delete/infra/*" {
  capabilities = ["update"]
}

path "secret/destroy/infra/*" {
  capabilities = ["update"]
}

path "secret/undelete/infra/*" {
  capabilities = ["update"]
}

path "secret/infrastructure/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Production secrets - read access
path "secret/data/prod/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/prod/*" {
  capabilities = ["read", "list"]
}

# Security secrets - full access
path "secret/data/security/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/metadata/security/*" {
  capabilities = ["read", "list"]
}

path "secret/delete/security/*" {
  capabilities = ["update"]
}

path "secret/destroy/security/*" {
  capabilities = ["update"]
}

path "secret/undelete/security/*" {
  capabilities = ["update"]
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

path "secret/dev/*" {
  capabilities = ["deny"]
}

path "sys/*" {
  capabilities = ["deny"]
}

path "auth/*" {
  capabilities = ["deny"]
}
