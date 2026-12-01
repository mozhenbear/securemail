#!/bin/bash
set -e

echo "Starting Rspamd Anti-Spam & Anti-Phishing Engine..."

# Wait up to 15s for Redis
echo "Waiting for Redis (redis:6379)..."
i=0
while ! nc -z redis 6379 2>/dev/null && [ $i -lt 15 ]; do
  sleep 1
  i=$((i + 1))
done
if [ $i -lt 15 ]; then
  echo "Redis is ready."
else
  echo "Warning: Redis wait timed out after 15s, continuing..."
fi

# Wait up to 15s for Unbound recursive DNS
echo "Waiting for Unbound DNS (unbound:53)..."
i=0
while ! nc -z unbound 53 2>/dev/null && [ $i -lt 15 ]; do
  sleep 1
  i=$((i + 1))
done

UNBOUND_IP=$(getent hosts unbound | awk '{print $1}' | head -n 1 || true)
if [ -n "$UNBOUND_IP" ]; then
  echo "Configuring Rspamd DNS resolver to Unbound ($UNBOUND_IP:53)..."
  cat > /etc/rspamd/local.d/options.inc <<EOF
dns {
  nameserver = ["${UNBOUND_IP}:53:10"];
  timeout = 2s;
  retransmits = 3;
}
EOF
else
  echo "Warning: Could not resolve unbound IP, keeping default DNS options."
fi

mkdir -p /var/lib/rspamd /run/rspamd
chown -R rspamd:rspamd /var/lib/rspamd /run/rspamd

exec /usr/sbin/rspamd -f -u rspamd -g rspamd
