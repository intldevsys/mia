#!/usr/bin/env bash
# Install the "mia" terminal assistant for the current user.
# Works on Linux Mint / Ubuntu / Debian. No root required.
set -euo pipefail

here="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 is required (sudo apt install -y python3)" >&2
  exit 1
fi

if [ ! -f "$here/mia" ]; then
  echo "error: mia not found next to this installer ($here)" >&2
  exit 1
fi

install -Dm755 "$here/mia" "$HOME/.local/bin/mia"
mkdir -p "$HOME/.config/mia"
chmod 700 "$HOME/.config/mia"

# Make sure ~/.local/bin is on PATH for future shells.
PATH_LINE='case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
if [ -f "$HOME/.bashrc" ] && ! grep -q '\.local/bin' "$HOME/.bashrc"; then
  printf '\n# Added by mia installer\n%s\n' "$PATH_LINE" >> "$HOME/.bashrc"
  echo "Added ~/.local/bin to PATH in ~/.bashrc (open a new terminal to pick it up)."
fi

if ! command -v tesseract >/dev/null 2>&1; then
  echo "Optional: install OCR support for photos/scans with:"
  echo "    sudo apt install -y tesseract-ocr"
fi

if ! command -v ssh >/dev/null 2>&1; then
  echo "Optional: install OpenSSH support for remote hosts with:"
  echo "    sudo apt install -y openssh-client"
fi

echo
echo "mia installed to $HOME/.local/bin/mia"
echo "Next step:  mia --setup"
