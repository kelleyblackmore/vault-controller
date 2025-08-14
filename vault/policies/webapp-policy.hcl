# Web Application Policy
# This policy grants access to web application secrets

# Web app secrets - read access
path "secret/apps/webapp/*" {
  capabilities = ["read", "list"]
}

# Database secrets for webapp
path "secret/db/webapp/*" {
  capabilities = ["read", "list"]
}

# API keys for webapp
path "secret/api/webapp/*" {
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

# Deny access to other paths
path "*" {
  capabilities = ["deny"]
}
