#!/bin/bash
set -e

REALM=${REALM:-EXAMPLE.COM}
DOMAIN=${DOMAIN:-example.com}
KDC_MASTER_PW=${KDC_MASTER_PW:-masterpass}
ADMIN_PW=${ADMIN_PW:-adminpass}
USER_PW=${USER_PW:-password}

if [ ! -f /var/lib/krb5kdc/principal ]; then
  printf "%s\n%s\n" "${KDC_MASTER_PW}" "${KDC_MASTER_PW}" | kdb5_util create -s -r ${REALM}
fi

service krb5-kdc start
service krb5-admin-server start

if ! kadmin.local -q "getprinc admin/admin" >/dev/null 2>&1; then
  kadmin.local -q "addprinc -pw ${ADMIN_PW} admin/admin"
fi

if ! kadmin.local -q "getprinc alice" >/dev/null 2>&1; then
  kadmin.local -q "addprinc -pw ${USER_PW} alice"
fi

kadmin.local -q "addprinc -randkey host/srv.${DOMAIN}"
kadmin.local -q "ktadd -k /var/krbdata/host.keytab host/srv.${DOMAIN}"
kadmin.local -q "addprinc -randkey HTTP/srv.${DOMAIN}"
kadmin.local -q "ktadd -k /var/krbdata/http.keytab HTTP/srv.${DOMAIN}"

echo "✅ KDC setup complete."

