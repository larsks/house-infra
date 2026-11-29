#!/bin/sh

. /run/secrets/vault.env

PAYLOAD=$(jq -n --arg r "$VAULT_ROLE_ID" --arg s "$VAULT_SECRET_ID" '{role_id: $r, secret_id: $s}')
CLIENT_TOKEN=$(curl -s --request POST --data "$PAYLOAD" "$VAULT_ADDR/v1/auth/keg/login" | jq -r '.auth.client_token')

printf "extracting pushover secrets\n" >&2
data=/output/pushover.json
curl -sSf -H "X-Vault-Token: $CLIENT_TOKEN" "$VAULT_ADDR/v1/house/data/service/alertmanager/pushover" |
  jq '.data.data' >"$data"

for key in pushover_token pushover_user_key; do
  printf "  extract secret %s\n" "$key" >&2
  jq -r ".$key" <"$data" >"/output/$key"
done
