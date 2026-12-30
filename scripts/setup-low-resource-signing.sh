#!/bin/sh
set -eu

echo "INFO: applying low-resource signing profile"

# Enable smartcard/signing services when available
systemctl enable pcscd 2>/dev/null || true

# Reduce resource usage: disable some heavy services if present
for svc in bluetooth ModemManager avahi-daemon cups; do
  systemctl disable "$svc" 2>/dev/null || true
  systemctl mask "$svc" 2>/dev/null || true
done

# Use lighter swappiness (helps small-RAM VMs)
if [ -d /etc/sysctl.d ]; then
  cat > /etc/sysctl.d/99-low-resource-signing.conf <<EOF
vm.swappiness=10
EOF
fi

# Create a small marker
mkdir -p /etc/digital-certificates
echo "low-resource-signing profile applied" > /etc/digital-certificates/profile.txt

echo "INFO: low-resource signing profile applied"
