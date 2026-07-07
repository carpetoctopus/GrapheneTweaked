#!/usr/bin/env bash


# This script downloads a list of files from grapheneos's github and puts them in the correct directory structure


# file urls
urls=(
    https://raw.githubusercontent.com/GrapheneOS/platform_frameworks_base/refs/tags/2026062800/packages/SystemUI/src/com/android/systemui/navigationbar/NavBarHelper.java
)

for url in "${urls[@]}"; do
    # extract the path portion (strip protocol and domain)
    path="${url#*://}"
    path="${path#*/}"
    
    # strip everything up to and including the first "platform_" occurrence
    if [[ "$path" == *platform_* ]]; then
        path="${path#*platform_}"
    fi
    
    # split into the first directory component and the remainder
    first="${path%%/*}"
    rest="${path#"$first"}"
    
    # remove the 'refs/tags/<timestamp>/' segment from the remainder
    rest="${rest#/refs/tags/*/}"
    
    # replace underscores in the first directory with slashes
    # (only applies to this segment; the rest is left exactly as-is)
    if [[ "$first" == *_* ]]; then
        first="${first//_//}"
    fi
    
    target_path="${first}/${rest}"
    
    # create directory structure and download
    mkdir -p "$(dirname "$target_path")"
    if curl -sL "$url" -o "$target_path"; then
        echo "✓ Downloaded: $target_path"
    else
        echo "✗ Failed to download: $url"
    fi
done
