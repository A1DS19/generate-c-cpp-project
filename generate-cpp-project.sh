#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(dirname "$(realpath "$0")")
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
generate_project cpp "$@"
