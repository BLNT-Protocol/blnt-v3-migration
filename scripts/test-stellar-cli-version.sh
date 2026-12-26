#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export BLEND_MIGRATION_LIBRARY_ONLY=true
# shellcheck source=scripts/localnet-migration.sh
source "${ROOT_DIR}/scripts/localnet-migration.sh"
unset BLEND_MIGRATION_LIBRARY_ONLY

fail_test() {
    printf 'not ok - %s\n' "$*" >&2
    exit 1
}

require_command() {
    :
}

stellar() {
    printf '%s\n' "${MOCK_STELLAR_VERSION}"
}

MOCK_STELLAR_VERSION='stellar 28.1.0 (test)'
validate_tools || fail_test 'required Stellar CLI version was rejected'

MOCK_STELLAR_VERSION='stellar 28.1.1 (test)'
if (validate_tools) 2>/dev/null; then
    fail_test 'newer Stellar CLI version was accepted'
fi

MOCK_STELLAR_VERSION='stellar 27.9.0 (test)'
if (validate_tools) 2>/dev/null; then
    fail_test 'older Stellar CLI version was accepted'
fi

printf 'ok - migration workflows require Stellar CLI version 28.1.0 exactly\n'

# shellcheck source=scripts/emissions-keeper.sh
source "${ROOT_DIR}/scripts/emissions-keeper.sh"

MOCK_STELLAR_VERSION='stellar 28.1.0 (test)'
validate_stellar_cli_version || fail_test 'keeper rejected Stellar CLI 28.1.0'

MOCK_STELLAR_VERSION='stellar 28.1.1 (test)'
if (validate_stellar_cli_version) 2>/dev/null; then
    fail_test 'keeper accepted Stellar CLI 28.1.1'
fi

printf 'ok - emissions keeper requires Stellar CLI version 28.1.0 exactly\n'

export BLEND_MAINNET_COMET_LIBRARY_ONLY=true
# shellcheck source=scripts/mainnet-comet-deployment.sh
source "${ROOT_DIR}/scripts/mainnet-comet-deployment.sh"
unset BLEND_MAINNET_COMET_LIBRARY_ONLY

MOCK_STELLAR_VERSION='stellar 28.1.0 (test)'
validate_stellar_cli_version || fail_test 'Comet workflow rejected Stellar CLI 28.1.0'

MOCK_STELLAR_VERSION='stellar 27.9.0 (test)'
if (validate_stellar_cli_version) 2>/dev/null; then
    fail_test 'Comet workflow accepted Stellar CLI 27.9.0'
fi

printf 'ok - standalone Comet workflow requires Stellar CLI version 28.1.0 exactly\n'
