# Mobile Application Policy
# This policy grants access to mobile application secrets

# Mobile app secrets - read access
path "secret/apps/mobileapp/*" {
  capabilities = ["read", "list"]
}

# API keys for mobile app
path "secret/api/mobileapp/*" {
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
