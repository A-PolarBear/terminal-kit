#!/usr/bin/env bash
# Install local Nerd Font (Maple Mono NF CN) on macOS for VS Code / Terminal
set -euo pipefail

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required: https://brew.sh" >&2
  exit 1
fi

brew install --cask font-maple-mono-nf-cn
echo ""
echo "Installed Maple Mono NF CN."
echo "Next: merge local-vscode/terminal-settings.json into your VS Code settings.json and reload VS Code."
