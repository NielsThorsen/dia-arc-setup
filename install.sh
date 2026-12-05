#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ -d "$HOME/DiaTweaks/.git" ]; then
    echo "Found existing ~/DiaTweaks repo."
else
    echo "Cloning DiaTweaks..."
    git clone --depth 1 https://github.com/JaceThings/DiaTweaks.git "$HOME/DiaTweaks"
fi

if [ -f "$repo/patches/diatweaks-custom.patch" ]; then
    if git -C "$HOME/DiaTweaks" apply --check "$repo/patches/diatweaks-custom.patch" 2>/dev/null; then
        echo "Applying custom DiaTweaks patch (centered Cmd+L & NewTabNextToCurrent switch fix)..."
        git -C "$HOME/DiaTweaks" apply "$repo/patches/diatweaks-custom.patch"
    else
        echo "Custom DiaTweaks patch already applied (or skipped due to local changes)."
    fi
fi

echo "Building and installing DiaTweaks..."
"$HOME/DiaTweaks/install.sh"

local_dir="$HOME/Library/Application Support/DiaPatches/local"
mkdir -p "$local_dir"
cp "$repo"/local/*.m "$local_dir/"

echo "Building local tweaks..."
diatweaks local build

echo "Importing DiaTweaks configuration..."
diatweaks -y import --replace "$repo/diatweaks-config.json"

echo ""
echo "Done! Relaunch Dia (Cmd+Q and reopen) to apply all tweaks."
echo "Tip: In Dia -> Settings -> Advanced, set Address Bar to 'Prefer Search Engine'."
