#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

APP_ID=moe.launcher.anime-games-launcher
ICON=anime-games-launcher/crates/anime-games-launcher/assets/images/icon.png

git submodule update --init --recursive

trap 'git -C anime-games-launcher checkout -- crates/anime-games-launcher/assets/images/icon.png' EXIT
magick "$ICON" -resize 512x512 "$ICON"

./flatpak-builder-tools/cargo/flatpak-cargo-generator.py \
    anime-games-launcher/Cargo.lock -o cargo-sources.json

flatpak-builder --user --force-clean --repo=repo \
    --install-deps-from=flathub build-dir "$APP_ID.yml"

flatpak build-bundle repo anime-games-launcher.flatpak "$APP_ID"

if [ "${1:-}" = "--install" ]; then
    flatpak install --user -y anime-games-launcher.flatpak
fi
