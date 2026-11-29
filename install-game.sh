#!/bin/bash
# Installs Arch Breaker 2 for the current user. The bar plugin opens this in a
# terminal so that, if pygame is missing, you can type your password for it.
# It fetches one fixed, tagged version of the game, never "whatever is latest".
set -euo pipefail

VERSION="v2.1.0"
REPO="https://github.com/the-grumpymonk/arch-breaker-2.git"
SRC="${XDG_CACHE_HOME:-$HOME/.cache}/arch-breaker-2-source"

pause() { echo; read -rsn1 -p "Press any key to close this window." || true; echo; }
trap 'echo; echo "Something went wrong, so the game was not installed."; echo "Ask for help at https://github.com/the-grumpymonk/arch-breaker-2/issues"; pause' ERR

echo "Installing Arch Breaker 2 ($VERSION)"
echo

if ! python3 -c "import pygame" >/dev/null 2>&1; then
  echo "The game needs Python's pygame. Installing it now; your password may be asked."
  omarchy pkg add python python-pygame
  echo
fi

rm -rf "$SRC"
git clone --quiet --depth 1 --branch "$VERSION" -- "$REPO" "$SRC"
sh "$SRC/packaging/install.sh"
rm -rf "$SRC"

echo
echo "Done! Click the Arch Breaker 2 icon in your bar to play."
pause
