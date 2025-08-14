# Read-Only Policy - Minimal access for monitoring and auditing
# This policy grants read-only access to assigned secrets

# Public secrets - read-only access
path "secret/data/public/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/public/*" {
  capabilities = ["read", "list"]
}

path "secret/info/*" {
  capabilities = ["read", "list"]
}

# Documentation secrets - read-only access
path "secret/data/docs/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/docs/*" {
  capabilities = ["read", "list"]
}

path "secret/documentation/*" {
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

# List permissions for shared secrets
path "shared/metadata" {
  capabilities = ["list"]
}

# Token management - minimal
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny all other access
path "*" {
  capabilities = ["deny"]
}
