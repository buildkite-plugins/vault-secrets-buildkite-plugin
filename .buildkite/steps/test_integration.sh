#!/bin/bash

set -eu

configEnv() {
  basedir="$( cd "$( dirname "$0" )" && cd ../.. && pwd )"
}

setupTestData() {
  . "${basedir}/.buildkite/steps/vault-init-tester.sh"
}

hydrate() {
  export VAULT_TOKEN="${VAULT_DEV_ROOT_TOKEN_ID:-}"
  export BUILDKITE_PIPELINE_SLUG="${BUILDKITE_PIPELINE_SLUG:-}"
  export BUILDKITE_PLUGIN_VAULT_SECRETS_SERVER="${BUILDKITE_PLUGIN_VAULT_SECRETS_SERVER:-}"

  . "${basedir}"/hooks/environment

}

assertEnv() {
  if [ "${TESTDATA_1:-}" == "foobar1" ] ; then
    echo "TESTDATA_1 is correct"
  else
    echo "TESTDATA_1 is not set and/or correct"
    exit 1
  fi

  if [ "${TESTDATA_2:-}" == "foobar2" ] ; then
    echo "TESTDATA_2 is correct"
  else
    echo "TESTDATA_2 is not set and/or correct"
    exit 1
  fi
}

assertSSH() {
  if _res="$(ssh-add -L | grep test-integration-key)"; then
    echo "SSH Key found in installed keys"
  else
    echo "SSH Key not found in installed keys"
    exit 1
  fi
}

configEnv
if [ -d /app ]; then
  echo "--- setup test data"
  setupTestData
  # Run each KV version in a subshell so secrets loaded from one mount
  # cannot make the other mount's assertions pass
  for mount in data/buildkite data-v2/buildkite; do
    (
      unset TESTDATA_1 TESTDATA_2
      export BUILDKITE_PLUGIN_VAULT_SECRETS_PATH="${mount}"
      echo "--- hydrate environment from ${mount}"
      hydrate
      echo "--- assert Env from ${mount}"
      assertEnv
      echo "--- assert SSH Keys loaded from ${mount}"
      assertSSH
    )
  done
  echo "--- All tests passed"
else
  echo "--- not in test container"
  exit 99
fi
