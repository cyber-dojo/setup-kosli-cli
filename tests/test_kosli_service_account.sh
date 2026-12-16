#!/usr/bin/env bash

# Tests that this action, besides installing the Kosli CLI, can supply the
# job's Kosli credentials. With kosli_service_account named, it exchanges the
# job's GitHub identity token for a short-lived Kosli token on every host in
# KOSLI_HOST. With none named, it leaves KOSLI_API_TOKEN to the caller.
#
# These tests read the YAML only. Whether Kosli accepts the exchange is shown
# by a real run of a calling repository's workflow.

readonly my_dir="$(cd "$(dirname "${0}")" && pwd)"
# shellcheck source=../bin/lib-yq.sh
source "${my_dir}/../bin/lib-yq.sh"

readonly ACTION='action.yml'
readonly EXCHANGE='kosli-dev/configure-kosli-credentials@ac98db7276f728abb270d9a2205015d8900fe929'

test_the_action_takes_an_optional_service_account_input()
{
  assertEquals \
    '{"required":false,"default":""}' \
    "$(query "${ACTION}" '.inputs.kosli_service_account | {required, default}')"
}

test_the_action_installs_the_cli_and_then_exchanges_for_a_token()
{
  local -r expected="$(jq --null-input --compact-output --arg uses "${EXCHANGE}" '[
    {
      if: null,
      uses: "kosli-dev/setup-cli-action@v5",
      with: {version: "${{ inputs.version }}"}
    },
    {
      if: "${{ inputs.kosli_service_account != '"''"' }}",
      uses: $uses,
      with: {
        host: "${{ env.KOSLI_HOST }}",
        org: "${{ env.KOSLI_ORG }}",
        "service-account": "${{ inputs.kosli_service_account }}"
      }
    }
  ]')"
  assertEquals \
    "${expected}" \
    "$(query "${ACTION}" '[.runs.steps[] | {if, uses, with}]')"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

# Prints, as compact JSON, the result of the jq filter $2 run over the YAML
# file $1, a path from the repository root.
query()
{
  _yq --output-format=json "${W}/${1}" | jq --compact-output "${2}"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

echo "::${0##*/}"
. ${my_dir}/shunit2_helpers.sh
. ${my_dir}/shunit2
