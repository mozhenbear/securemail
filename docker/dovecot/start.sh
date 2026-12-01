#!/bin/bash
set -e

echo "Starting Dovecot service..."

# Wait for DB to be ready
echo "Waiting for MySQL database..."
while ! nc -z db 3306; do
  sleep 1
done
echo "MySQL is up, configuring Dovecot..."

# Ensure vmail directory has correct permissions
mkdir -p /var/mail/vhosts
chown -R vmail:vmail /var/mail/vhosts

# Compile global Sieve filter for auto-moving spam to Junk
mkdir -p /var/lib/dovecot/sieve
if [ -f /etc/dovecot/sieve/before/spam-to-junk.sieve ]; then
  cp /etc/dovecot/sieve/before/spam-to-junk.sieve /var/lib/dovecot/sieve/spam-to-junk.sieve
  sievec /var/lib/dovecot/sieve/spam-to-junk.sieve
  chmod 644 /var/lib/dovecot/sieve/*
fi

# Start Dovecot in foreground
exec /usr/sbin/dovecot -F
