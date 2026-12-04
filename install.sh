#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if ! command -v diatweaks >/dev/null 2>&1; then
    echo "Installing DiaTweaks..."
    if [ -d "$HOME/DiaTweaks/.git" ]; then
        git -C "$HOME/DiaTweaks" pull --ff-only
    else
        git clone --depth 1 https://github.com/JaceThings/DiaTweaks.git "$HOME/DiaTweaks"
    fi
    "$HOME/DiaTweaks/install.sh"
fi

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
