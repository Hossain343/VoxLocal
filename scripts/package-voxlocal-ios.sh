#!/usr/bin/env bash
# Package the unsigned device build as an IPA for subsequent signing.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/voxlocal/build/ios/iphoneos/Runner.app"
IPA="$ROOT/voxlocal/build/voxlocal-ios-unsigned.ipa"
[[ -d "$APP" ]] || { echo "Missing iOS app: $APP" >&2; exit 1; }
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
mkdir -p "$STAGING/Payload"
ditto "$APP" "$STAGING/Payload/Runner.app"
rm -f "$IPA"
ditto -c -k --keepParent "$STAGING/Payload" "$IPA"
printf 'Unsigned IPA: %s\n' "$IPA"
