#!/usr/bin/env bash

# Abort on error, undefined variable usage, or failed pipeline segment.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/check_swift_compile.sh [options]

Checks whether the WalkInWatch iOS target compiles by running an Xcode build
against the iOS Simulator SDK. The script disables code signing so it can run
in CI or on developer machines without provisioning profiles.

Options:
  --scheme <name>          Xcode scheme to build (default: walkinwatch-ios)
  --configuration <name>   Build configuration (default: Debug)
  --sdk <sdk>              SDK identifier (default: iphonesimulator)
  --destination <spec>     xcodebuild destination (default: generic/platform=iOS Simulator)
  --verbose                Do not pass -quiet to xcodebuild
  -h, --help               Show this help message and exit
EOF
}

SCHEME="walkinwatch-ios"
CONFIGURATION="Debug"
SDK="iphonesimulator"
DESTINATION="generic/platform=iOS Simulator"
VERBOSE=0

while (($#)); do
  case "$1" in
    --scheme)
      SCHEME="$2"
      shift 2
      ;;
    --configuration)
      CONFIGURATION="$2"
      shift 2
      ;;
    --sdk)
      SDK="$2"
      shift 2
      ;;
    --destination)
      DESTINATION="$2"
      shift 2
      ;;
    --verbose)
      VERBOSE=1
      shift 1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "xcodebuild is required but was not found on PATH." >&2
  exit 127
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROJECT_FILE="${PROJECT_DIR}/walkinwatch-ios.xcodeproj"

if [[ ! -d "${PROJECT_FILE}" ]]; then
  echo "Expected Xcode project at ${PROJECT_FILE}, but it was not found." >&2
  exit 66
fi

LOG_FILE="${TMPDIR:-/tmp}/walkinwatch-ios-compile-$(date +%s).log"

cleanup() {
  local exit_code=$?
  if [[ ${exit_code} -eq 0 ]]; then
    rm -f "${LOG_FILE}"
  else
    echo "⚠️  Build failed; preserving log at ${LOG_FILE}" >&2
  fi
}
trap cleanup EXIT

echo "➡️  Checking Swift compilation for scheme '${SCHEME}' (${CONFIGURATION}, ${SDK})."
echo "    Log file: ${LOG_FILE}"

CMD=(
  xcodebuild
  -project "${PROJECT_FILE}"
  -scheme "${SCHEME}"
  -configuration "${CONFIGURATION}"
  -sdk "${SDK}"
  -destination "${DESTINATION}"
)

if [[ "${VERBOSE}" -eq 0 ]]; then
  CMD+=(-quiet)
fi

CMD+=(
  CODE_SIGN_STYLE=Automatic
  CODE_SIGNING_ALLOWED=NO
  CODE_SIGNING_REQUIRED=NO
  ALWAYS_SEARCH_USER_PATHS=NO
  clean
  build
)

printf '    %s\n' "$(printf '%q ' "${CMD[@]}")"

# Run xcodebuild with code signing disabled so CI/local runs do not require certificates.
"${CMD[@]}" | tee "${LOG_FILE}"

echo "✅ Swift compilation completed successfully."
