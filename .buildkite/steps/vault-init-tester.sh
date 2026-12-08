#!/bin/bash

# This token is defined in docker-compose.yml and is for testing ONLY!!!!!!
AUTH_TOKEN="${BUILDKITE_PLUGIN_VAULT_SECRETS_AUTH_TOKEN:-}"
PROJECT=${BUILDKITE_PIPELINE_SLUG:-foobar_project}
: "${VAULT_ADDR?Variable VAULT_ADDR needs to be defined}"


if [ ! "$(vault login token="$AUTH_TOKEN")" ]; then
   echo "Vault login failed"
   exit 1
fi

if [ ! "$(vault secrets enable -path=data/buildkite kv)" ];then
   echo "Failed to enable secrets engine"
   exit 1
fi

# [ $? -eq 0 ] && vault secrets enable -path=data/buildkite kv

if [ ! "$(vault secrets enable -path=data-v2/buildkite kv-v2)" ];then
   echo "Failed to enable KV v2 secrets engine"
   exit 1
fi

TESTDATA_1="foobar1"
TESTDATA_2="foobar2"

# Generate an ssh key for testing
ssh-keygen -t rsa -f /id_rsa -q -P "" -C "test-integration-key"

# Write the same secrets to the KV v1 and KV v2 mounts
for mount in data/buildkite data-v2/buildkite; do
  vault kv put "${mount}"/env TESTDATA_1="${TESTDATA_1}"
  vault kv put "${mount}"/"${PROJECT}"/env TESTDATA_2="${TESTDATA_2}"
  vault kv put "${mount}"/private_ssh_key ssh_key="$(cat /id_rsa)"
done
