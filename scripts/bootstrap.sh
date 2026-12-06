#!/usr/bin/env bash
# Sets up the Xcode project on a teammate's Mac.
# Usage (from the repo root):  ./scripts/bootstrap.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "→ Installing XcodeGen via Homebrew…"
    brew install xcodegen
  else
    echo "✗ XcodeGen is missing and Homebrew is not installed."
    echo "  Install Homebrew from https://brew.sh, then run this script again."
    exit 1
  fi
fi

if [ ! -f Config/Local.xcconfig ]; then
  echo
  echo "Your Apple Team ID is in Xcode → Settings → Accounts → (your Apple ID) → Team."
  echo "For a free personal team, it is the 10-character ID shown in the signing settings."
  read -r -p "Team ID (press Enter to skip and pick the team in Xcode instead): " TEAM
  {
    echo "// Personal settings — not committed."
    if [ -n "${TEAM}" ]; then echo "DEVELOPMENT_TEAM = ${TEAM}"; fi
  } > Config/Local.xcconfig
fi

echo "→ Generating Vestire.xcodeproj…"
xcodegen generate
echo "✓ Done. Opening Xcode…"
open Vestire.xcodeproj
