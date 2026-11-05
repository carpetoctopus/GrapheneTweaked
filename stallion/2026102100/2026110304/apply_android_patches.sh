#!/usr/bin/env bash

SCRIPT_DIR="$( dirname -- "$( readlink -f -- "$0"; )"; )"

# apply patches
"$SCRIPT_DIR"/apply_patches.sh android "$@"
