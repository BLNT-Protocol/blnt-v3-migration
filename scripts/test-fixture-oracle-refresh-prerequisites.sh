#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export BLEND_MIGRATION_LIBRARY_ONLY=true
# shellcheck source=scripts/localnet-migration.sh
source "${ROOT_DIR}/scripts/localnet-migration.sh"
unset BLEND_MIGRATION_LIBRARY_ONLY
# shellcheck source=scripts/sep41-assets-pool.sh
source "${ROOT_DIR}/scripts/sep41-assets-pool.sh"

fail_test() {
    printf 'not ok - %s\n' "$*" >&2
    exit 1
}

missing_dir="$(mktemp -d)"
trap 'rmdir "${missing_dir}"' EXIT
V3_TEST_SEP40_ORACLE_WASM="${missing_dir}/missing-oracle.wasm"
SEP41_TOKEN_WASM="${missing_dir}/missing-token.wasm"

require_modeled_pool_fixture || fail_test 'modeled-pool fixture was rejected'
require_reserve_loss_fixture || fail_test 'reserve-loss fixture was rejected'
require_sep41_pool_fixture || fail_test 'SEP-41 fixture was rejected'

if (require_modeled_pool_support) 2>/dev/null; then
    fail_test 'modeled-pool deployment accepted a missing oracle WASM'
fi
if (require_reserve_loss_support) 2>/dev/null; then
    fail_test 'reserve-loss deployment accepted a missing oracle WASM'
fi
if (require_sep41_pool_support) 2>/dev/null; then
    fail_test 'SEP-41 deployment accepted missing contract WASMs'
fi

printf 'ok - fixture-oracle refresh prerequisites do not require local WASMs\n'
printf 'ok - deployment prerequisites still require local WASMs\n'
