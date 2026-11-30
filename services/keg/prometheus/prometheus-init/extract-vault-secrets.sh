#!/bin/sh

set -e -o pipefail

. /run/secrets/vault.env

PAYLOAD=$(jq -n --arg r "$VAULT_ROLE_ID" --arg s "$VAULT_SECRET_ID" '{role_id: $r, secret_id: $s}')
CLIENT_TOKEN=$(curl -s --request POST --data "$PAYLOAD" "$VAULT_ADDR/v1/auth/keg/login" | jq -r '.auth.client_token')

printf "extracting garage metrics token\n" >&2
curl -sSf -H "X-Vault-Token: $CLIENT_TOKEN" "$VAULT_ADDR/v1/house/data/service/garage" |
  jq -r '.data.data.metrics_token' >"/output/garage_metrics_token"

[ -s "/output/garage_metrics_token" ] || {
  echo "ERROR: failed to extract secret \"garage_metrics_token\" from vaul" >&2
  exit 1
}
