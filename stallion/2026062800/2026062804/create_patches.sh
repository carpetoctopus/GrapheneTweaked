#!/usr/bin/env bash

SCRIPT_DIR="$( dirname -- "$( readlink -f -- "$0"; )"; )"

for dir in "$SCRIPT_DIR"/*/*/; do
    [ -d "$dir" ] || continue
    (cd "$dir" && diff -U10 --unified --recursive --new-file --ignore-space-change original modified > tweaks.patch)
done

