#!/bin/sh

set -e -o pipefail

. /run/secrets/vault.env

PAYLOAD=$(jq -n --arg r "$VAULT_ROLE_ID" --arg s "$VAULT_SECRET_ID" '{role_id: $r, secret_id: $s}')
CLIENT_TOKEN=$(curl -s --request POST --data "$PAYLOAD" "$VAULT_ADDR/v1/auth/keg/login" | jq -r '.auth.client_token')

data=/output/garage.json
printf "extracting garage secrets\n" >&2
curl -sSf -H "X-Vault-Token: $CLIENT_TOKEN" "$VAULT_ADDR/v1/house/data/service/garage" | jq '.data.data' >"$data"
[ -s "$data" ] || {
  echo "ERROR: failed to extract secrets from vaul" >&2
  exit 1
}

for key in admin_token metrics_token rpc_secret; do
  printf "  extract secret %s\n" "$key" >&2
  jq -r ".$key" <"$data" >"/output/$key"
  [ -s "/output/$key" ] || {
    echo "ERROR: failed to extract secret \"$key\" from vaul" >&2
    exit 1
  }
done
