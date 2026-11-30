#!/bin/sh

. /run/secrets/vault.env

PAYLOAD=$(jq -n --arg r "$VAULT_ROLE_ID" --arg s "$VAULT_SECRET_ID" '{role_id: $r, secret_id: $s}')
CLIENT_TOKEN=$(curl -s --request POST --data "$PAYLOAD" "$VAULT_ADDR/v1/auth/keg/login" | jq -r '.auth.client_token')

set -e -o pipefail

for svc in $HTPASSWD_SERVICES; do
  passwdfile="/output/htpasswd.$svc"
  printf "generating htpasswd file for %s\n" "$svc" >&2
  : >"$passwdfile"
  curl -sSf -H "X-Vault-Token: $CLIENT_TOKEN" "$VAULT_ADDR/v1/house/data/service/$svc/htpasswd" |
    jq -r '.data.data|to_entries[]|"\(.key):\(.value)"' | while IFS=: read -r username password; do
    printf '%s' "$password" | htpasswd -i -B "$passwdfile" "$username"
  done
done
