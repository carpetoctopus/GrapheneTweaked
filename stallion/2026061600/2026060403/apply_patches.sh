#!/usr/bin/env bash

SCRIPT_DIR="$( dirname -- "$( readlink -f -- "$0"; )"; )"

# require PATCH_SUBDIR argument
PATCH_SUBDIR="${1:?Usage: $0 <android|kernel> [target_dir]}"

# use provided argument as target dir, otherwise fall back to cwd
TARGET_DIR="${2:-.}"
if ! cd "$TARGET_DIR"; then
    echo "error, cannot access target directory '$TARGET_DIR'" >&2
    exit 1
fi

# for each subdir in order
patch_cmd='patch --unified -p1 --no-backup-if-mismatch --reject-file -'
for dir in $(ls -1vd "$SCRIPT_DIR"/"$PATCH_SUBDIR"/*); do    
    [ -d "$dir" ] || continue
    echo ""
    
    # apply patch file if any
    patch_file="$dir/tweaks.patch"
    if [ -f "$patch_file" ]; then
        echo "applying $patch_file..."
        $patch_cmd --forward < "$patch_file"
    fi

    # copy data if any
    data_dir="$dir/data"
    if [ -d "$data_dir" ]; then
        echo "copying files in $data_dir..."
        cp -RL $data_dir/* ./
    fi
done
