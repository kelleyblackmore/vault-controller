# Shared Secrets Policy
# This policy grants access to shared secrets that all users can access

# Shared secrets - read access for all users
path "shared/data/*" {
  capabilities = ["read", "list"]
}

path "shared/metadata/*" {
  capabilities = ["read", "list"]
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
