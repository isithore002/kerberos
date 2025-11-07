#!/bin/bash
set -e

ROLE=${ROLE:-client}
REALM=${REALM:-EXAMPLE.COM}
DOMAIN=${DOMAIN:-example.com}

cat >/etc/krb5.conf <<EOF
[libdefaults]
 default_realm = ${REALM}
 dns_lookup_realm = false
 dns_lookup_kdc = false

[realms]
 ${REALM} = {
  kdc = kdc
  admin_server = kdc
 }

[domain_realm]
 .${DOMAIN} = ${REALM}
 ${DOMAIN} = ${REALM}
EOF

if [ "$ROLE" = "kdc" ]; then
  /kdc-init.sh
  tail -F /var/log/krb5kdc.log /var/log/syslog || tail -F /var/log/krb5kdc.log
elif [ "$ROLE" = "service" ]; then
  echo "Waiting for host.keytab..."
  while [ ! -f /var/krbdata/host.keytab ]; do sleep 1; done
  cp /var/krbdata/host.keytab /etc/krb5.keytab
  chmod 600 /etc/krb5.keytab
  useradd -m -s /bin/bash svc
  echo "svc:svc" | chpasswd
  sed -i 's/#GSSAPIAuthentication no/GSSAPIAuthentication yes/' /etc/ssh/sshd_config
  sed -i 's/#GSSAPICleanupCredentials yes/GSSAPICleanupCredentials yes/' /etc/ssh/sshd_config
  service ssh start
  tail -F /var/log/auth.log || sleep infinity
else
  useradd -m -s /bin/bash alice
  echo "alice:password" | chpasswd
  /bin/bash
fi

