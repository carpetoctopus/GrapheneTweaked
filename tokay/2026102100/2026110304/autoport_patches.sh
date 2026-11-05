#!/usr/bin/env bash

# Configuration
patch_cmd='patch --unified -p1 --no-backup-if-mismatch --reject-file - --forward'

SCRIPT_DIR="$( dirname -- "$( readlink -f -- "$0"; )"; )"
MODIF_TAGNAME="$(basename "$SCRIPT_DIR")"
ORIG_TAGNAME="$(basename "$(dirname "$SCRIPT_DIR")")"
MODEL_NAME="$(basename "$(dirname $(dirname "$SCRIPT_DIR"))")"

# Function: Takes a URL and outputs a path
url_to_path() {
    local url="$1"
    if [[ -z "$url" ]]; then
        echo "Error: No URL provided." >&2
        return 1
    fi
    
    local src_type="$2"
    if [[ -z "$src_type" ]]; then
        echo "Error: No source type provided." >&2
        return 1
    fi
    
    local path="${url#*://}"
    path="${path#*/}"
    
    if [[ "$src_type" == android ]]; then
        # strip everything up to and including the first "platform_" occurrence
        if [[ "$path" == *platform_* ]]; then
            path="${path#*platform_}"
        fi
        # split into the first directory component and the remainder
        local first="${path%%/*}"
        local rest="${path:${#first}}"
        # remove the 'refs/tags/<timestamp>/' segment from the remainder
        rest="${rest#/refs/tags/*/}"
        # replace underscores in the first directory with slashes
        if [[ "$first" == *_* ]]; then
            first="${first//_//}"
        fi
        # output final path
        echo "${first}/${rest}"
    
    elif [[ "$src_type" == kernel ]]; then
        local url_path="${url#*://}"
        if [[ "$url_path" == raw.githubusercontent.com/GrapheneOS/kernel_common-* ]]; then
            # Format: raw.githubusercontent.com/GrapheneOS/kernel_common-XX.XX/refs/heads/<BRANCH>/<PATH>
            url_path="${url_path#*refs/heads/}"
            url_path="${url_path#*/}"
            url_path="${url_path%%\?*}"
            echo common/ack/"$url_path"
        elif [[ "$url_path" == gitlab.com/grapheneos/kernel_pixel_* ]]; then
            # Format: gitlab.com/grapheneos/kernel_pixel_XX.XX/-/raw/<BRANCH>/<PATH>?ref_type=heads
            url_path="${url_path#*-/raw/}"
            url_path="${url_path#*/}"
            url_path="${url_path%%\?*}"
            echo "$url_path"
        else
            echo "Error: url '$url_path' is not a known source for type $src_type."
            return 1
        fi
    
    else
        echo "Error: '$src_type' is not a known source type." >&2
        return 1
    fi
}

# Function: Takes a path and outputs a URL
path_to_url() {
    local path="$1"
    if [[ -z "$path" ]]; then
        echo "Error: No path provided." >&2
        return 1
    fi
    
    local src_type="$2"
    if [[ -z "$src_type" ]]; then
        echo "Error: No source type provided." >&2
        return 1
    fi

    if [[ "$src_type" == android ]]; then
        local repo=""
        local internal_path=""
        if [[ "$path" == packages/apps/* ]]; then
            # Extract the component name (e.g., Updater from packages/apps/Updater/...)
            local component="${path#packages/apps/}"
            component="${component%%/*}"
            repo="platform_packages_apps_${component}"
            # Internal path is the part of the path after the component directory
            internal_path="${path#packages/apps/${component}/}"
        elif [[ "$path" == frameworks/* ]]; then
            # Extract the component name (e.g., base from frameworks/base/...)
            local component="${path#frameworks/}"
            component="${component%%/*}"
            repo="platform_frameworks_${component}"
            # Internal path is the part of the path after the component directory
            internal_path="${path#frameworks/${component}/}"
        elif [[ "$path" == build/* ]]; then
            repo="platform_build"
            internal_path="${path#build/}"
        else
            echo "Error: Path '$path' does not match a known pattern." >&2
            return 1
        fi
        
        echo "https://raw.githubusercontent.com/GrapheneOS/${repo}/refs/tags/${ORIG_TAGNAME}/${internal_path}"
    
    elif [[ "$src_type" == kernel ]]; then
        if [[ "$path" == common/ack/* ]]; then
            internal_path="${path#common/ack/}"
            echo "https://raw.githubusercontent.com/GrapheneOS/kernel_common-6.1/refs/heads/17/${internal_path}"
        else
            if [[ "$MODEL_NAME" == stallion ]]; then
                echo "https://gitlab.com/grapheneos/kernel_pixel_6.1/-/raw/17-stallion/${path}?ref_type=heads"
            elif [[ "$MODEL_NAME" == tokay ]]; then
                echo "https://gitlab.com/grapheneos/kernel_pixel_6.1/-/raw/17/${path}?ref_type=heads"
            else
                echo "Error: '$MODEL_NAME' is not a known device model." >&2
                return 1
            fi
        fi
    
    else
        echo "Error: '$src_type' is not a known source type." >&2
        return 1
    fi
}

# Function: Takes a URL and downloads it to the appropriate path
download_url() {
    local url="$1"
    if [[ -z "$url" ]]; then
        echo "Error: No URL provided." >&2
        return 1
    fi
    
    local src_type="$2"
    if [[ -z "$src_type" ]]; then
        echo "Error: No source type provided." >&2
        return 1
    fi
    
    local target_path
    target_path=$(url_to_path "$url" "$src_type")
    
    if [[ -z "$target_path" ]]; then
        echo "Error: Could not determine target path for URL '$url'." >&2
        return 1
    fi
    
    mkdir -p "$(dirname "$target_path")"
    if curl -sL "$url" -o "$target_path"; then
        echo "Downloaded '$url' at $target_path"
        return 0
    else
        echo "Error: Failed to download '$url'."
        return 1
    fi
}

# Function: Recursively replace all files in the provided directory with updated versions from the remote source
update_files() {
    local basepath="$1"
    if [[ -z "$basepath" ]]; then
        echo "Error: No base path provided." >&2
        return 1
    fi
    
    local src_type="$2"
    if [[ -z "$src_type" ]]; then
        echo "Error: No source type provided." >&2
        return 1
    fi
    
    if [[ ! -d "$basepath" ]]; then
        echo "Error: $basepath is not a directory."
        return 1
    fi
    oldpath="$PWD"
    cd $basepath
    
    local failed=0
    for path in $(find . -type f); do
        # remove leading ./
        path="${path#./}"
        
        # convert path to url
        local url
        url=$(path_to_url "$path" "$src_type") || { failed=1; continue; }
        
        # download url
        download_url "$url" "$src_type" || failed=1
    done
    
    cd $oldpath
    return $failed
}

# Function: Recursively try to apply provided patch file to all files in provided directory
patch_files() {
    local basepath="$1"
    if [[ -z "$basepath" ]]; then
        echo "Error: No base path provided." >&2
        return 1
    fi
    if [[ ! -d "$basepath" ]]; then
        echo "Error: $basepath is not a directory."
        return 1
    fi
    
    local patchpath="$2"
    if [[ -z "$patchpath" ]]; then
        echo "Error: No patch file provided." >&2
        return 1
    fi
    if [[ ! -f "$patchpath" ]]; then
        echo "Error: $patchpath is not a file."
        return 1
    fi
    
    patchpath="$(realpath $patchpath)"
    oldpath="$PWD"
    cd "$basepath"
    
    failed=0
    $patch_cmd < "$patchpath" || failed=1
    
    cd "$oldpath"
    return $failed
}

# Function: Try to automatically port old patch code/data to new version
port_old() {
    # find the patched code with the highest original tag number < current original tag number
    # list directories | extract basenames | keep only numbers | filter for numbers strictly less than $mynum | sort numerically | get the last (largest) number
    lastorigtag=$(ls -1vd "$SCRIPT_DIR"/../../* | xargs -I {} basename {} | grep -E '^[0-9]+$' | awk -v limit="$ORIG_TAGNAME" '$1 < limit' | sort -n | tail -n 1)
    if [[ -z "$lastorigtag" ]]; then
        echo "Error: No patch code for original tag number less than $ORIG_TAGNAME found."
        return 1
    fi

    # find the patched code with the highest modified tag number for this original tag number
    lastmodiftag=$(ls -1vd "$SCRIPT_DIR"/../../"$lastorigtag"/* | xargs -I {} basename {} | grep -E '^[0-9]+$' | sort -n | tail -n 1)
    if [[ -z "$lastmodiftag" ]]; then
        echo "Error: No patch code for original tag n°$lastorigtag found."
        return 1
    fi
    
    echo "New original tag n°$ORIG_TAGNAME"
    echo "New modified tag n°$MODIF_TAGNAME"
    echo "Old original tag n°$lastorigtag"
    echo "Old modified tag n°$lastmodiftag"
    
    lastscriptdir="$SCRIPT_DIR/../../$lastorigtag/$lastmodiftag"
    
    local failed=0
    # for each type subdirectory (android, kernel, etc.)
    for lasttype_subdir in $(ls -1vd "$lastscriptdir"/*); do
        [ -d "$lasttype_subdir" ] || continue
        
        feat_type="$(basename "$lasttype_subdir")"
        echo ""
        echo "Features type $feat_type"
        
        # for each feature subdirectory (1, 2, etc.)
        for lastfeat_subdir in $(ls -1vd "$lasttype_subdir"/*); do
            [ -d "$lastfeat_subdir" ] || continue
            
            feat_num="$(basename "$lastfeat_subdir")"
            echo ""
            echo "Feature n°$feat_num" 
            
            newfeat_subdir="$SCRIPT_DIR/$feat_type/$feat_num"
            mkdir -p "$newfeat_subdir"
            
            # copy the old data
            last_data="$lastfeat_subdir/data"
            new_data="$newfeat_subdir/data"
            if [[ -d "$last_data" && ! -d "$new_data" ]]; then
                cp -r "$last_data" "$new_data"
            fi
            
            # copy old original and update if not already done
            last_orig="$lastfeat_subdir/original"
            new_orig="$newfeat_subdir/original"
            if [[ ! -d "$last_orig" ]]; then
                echo "Error: $lastfeat_subdir does not contain original code to be patched."
                failed=1
                continue
            fi
            if [[ ! -d "$new_orig" ]]; then
                cp -r "$last_orig" "$new_orig"
                if ! update_files "$new_orig" "$feat_type"; then
                    failed=1
                    continue
                fi
            else
                echo "Updated original code already downloaded"
            fi
            
            # try to apply the old patch if necessary
            last_patch="$lastfeat_subdir/tweaks.patch"
            new_patch="$newfeat_subdir/tweaks.patch"
            new_modif="$newfeat_subdir/modified"
            if [[ ! -f "$last_patch" ]]; then
                echo "Error: $last_patch does not exist."
                failed=1
                continue
            fi
            if [[ -f "$new_patch" ]]; then
                echo "New patch "$new_patch" already exists"
            else
                cp "$last_patch" "$new_patch"
            fi
            rm -rf "$new_modif"
            cp -r "$new_orig" "$new_modif"
            if ! patch_files "$new_modif" "$new_patch"; then
                #rm -rf "$new_modif"
                #rm -rf "$new_patch"
                failed=1
                continue
            fi
        done
    done
    
    return $failed
}

port_old
