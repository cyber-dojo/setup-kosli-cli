#!/usr/bin/env bash

# Tests that this action only installs the Kosli CLI. A job's Kosli
# credentials come from cyber-dojo/kosli-credentials, in the step straight
# before the job's Kosli steps, so the five minute token is fresh when used.
#
# These tests read the YAML only.

readonly my_dir="$(cd "$(dirname "${0}")" && pwd)"
# shellcheck source=../bin/lib-yq.sh
source "${my_dir}/../bin/lib-yq.sh"

readonly ACTION='action.yml'

test_the_only_input_is_the_cli_version()
{
  assertEquals \
    '{"version":{"required":false,"default":"latest"}}' \
    "$(query "${ACTION}" '.inputs | map_values({required, default})')"
}

test_the_only_step_installs_the_cli()
{
  assertEquals \
    '[{"if":null,"uses":"kosli-dev/setup-cli-action@v5","with":{"version":"${{ inputs.version }}"}}]' \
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
