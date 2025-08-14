# Security Team Policy
# This policy grants access to security-related secrets and operations

# Security secrets - full access
path "secret/security/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# PKI secrets engine
path "pki/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Transit secrets engine
path "transit/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# SSL/TLS certificates
path "secret/certs/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

path "secret/ssl/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Health checks
path "sys/health" {
  capabilities = ["read"]
}

# Token management - limited
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
