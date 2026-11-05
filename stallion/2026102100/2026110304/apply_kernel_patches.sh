#!/usr/bin/env bash

SCRIPT_DIR="$( dirname -- "$( readlink -f -- "$0"; )"; )"

"$SCRIPT_DIR"/apply_patches.sh kernel "$@"
