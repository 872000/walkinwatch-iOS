#!/usr/bin/env bash

# Launch Terminal-safe wrapper around the Swift compile check so Finder users
# can double-click this file to validate builds.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_SCRIPT="${SCRIPT_DIR}/scripts/check_swift_compile.sh"

if [[ ! -x "${TARGET_SCRIPT}" ]]; then
  echo "Missing compile script at ${TARGET_SCRIPT}" >&2
  exit 66
fi

echo "Starting Swift compile check…"
echo

# Replace the current shell with the actual compile script to avoid orphaned
# processes if the user closes the Terminal window mid-run.
exec "${TARGET_SCRIPT}"
