# Vault Server Configuration
# This file configures the Vault server with LDAP integration and security features

# Storage backend - using file storage for development
storage "file" {
  path = "/vault/data"
}

# HTTP listener
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = 1  # Disable TLS for development - enable in production
}

# API listener for internal communication
listener "tcp" {
  address     = "127.0.0.1:8201"
  tls_disable = 1
  purpose     = "api"
}

# Telemetry configuration
telemetry {
  prometheus_retention_time = "24h"
  disable_hostname         = true
}

# Audit logging
audit "file" {
  file_path = "/vault/logs/audit.log"
  log_raw   = false
}

# HA configuration (for production)
# ha_storage "consul" {
#   address = "consul:8500"
#   path    = "vault/"
#   token   = "your-consul-token"
# }

# Seal configuration (for production)
# seal "awskms" {
#   region     = "us-east-1"
#   kms_key_id = "alias/vault-key"
# }

# Default lease TTL
default_lease_ttl = "1h"

# Maximum lease TTL
max_lease_ttl = "24h"

# UI configuration
ui = true

# Disable mlock for development (enable in production)
disable_mlock = true

# Log level
log_level = "info"

# Plugin directory
plugin_directory = "/vault/plugins"

# Enable raw response headers
raw_storage_endpoint = true

# Enable response wrapping
enable_response_wrapping = true

# Enable audit logging
enable_audit_logging = true
