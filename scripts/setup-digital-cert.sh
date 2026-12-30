#!/bin/sh
set -eu

CERT_NAME="${1:-}"
CERT_DIR="/etc/digital-certificates"
CERT_PATH="${CERT_DIR}/${CERT_NAME}"

echo "INFO: configuring digital certificate ${CERT_NAME}"
mkdir -p "${CERT_DIR}"
chmod 755 "${CERT_DIR}"

if [ -n "${CERT_NAME}" ] && [ -f "${CERT_PATH}" ]; then
  chmod 644 "${CERT_PATH}" || true
  chown root:root "${CERT_PATH}" || true
fi

# If a public cert was copied into /usr/local/share/ca-certificates, update trust store
if command -v update-ca-certificates >/dev/null 2>&1; then
  update-ca-certificates || true
fi

# Create helper info for the user
cat > "${CERT_DIR}/README.txt" <<EOF
Digital certificate integration
===============================

The certificate file was copied to:
  ${CERT_PATH}

Common usage:
- Browser (Firefox/Chrome): import the certificate from this path.
  For .p12/.pfx files, import as "Your Certificates" (contains private key).
- System/NSS tools: use libnss3-tools (certutil/pk12util) if needed.

Security note:
- Protect this file. A .p12/.pfx may contain a private key.
- Remove it after import if your policy requires.
EOF

echo "INFO: digital certificate setup complete"
