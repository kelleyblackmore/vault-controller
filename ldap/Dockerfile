FROM osixia/openldap:1.5.0

# Copy custom configuration
COPY config/ /container/service/slapd/assets/config/
COPY ssl/ /container/service/slapd/assets/certs/

# Set environment variables
ENV LDAP_ORGANISATION="Vault Organization"
ENV LDAP_DOMAIN="vault.local"
ENV LDAP_ADMIN_PASSWORD="admin123"
ENV LDAP_CONFIG_PASSWORD="config123"
ENV LDAP_READONLY_USER="true"
ENV LDAP_READONLY_USER_USERNAME="readonly"
ENV LDAP_READONLY_USER_PASSWORD="readonly123"

# Copy initialization scripts
COPY init/ /container/service/slapd/assets/config/bootstrap/ldif/custom/

# Expose ports
EXPOSE 389 636

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD ldapsearch -x -H ldap://localhost:389 -b dc=vault,dc=local -D cn=admin,dc=vault,dc=local -w admin123
