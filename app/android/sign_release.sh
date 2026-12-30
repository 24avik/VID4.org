#!/usr/bin/env bash
set -euo pipefail

# Local production release-signing helper for Vid4.org (org.vid4.player).
# Run this on your own machine so your private signing keystore never leaves your device.
#
# Usage:
#   ./android/sign_release.sh path/to/Vid4.org-release.apk   # Re-sign an existing APK
#   ./android/sign_release.sh --build                         # Build & sign from source
#   ./android/sign_release.sh --create-keystore [output.jks]  # Generate a new RSA-4096 PKCS12 keystore
#
# Environment variables (optional; otherwise you will be prompted securely):
#   VID4_KEYSTORE_PATH, VID4_KEYSTORE_PASSWORD, VID4_KEY_ALIAS, VID4_KEY_PASSWORD

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$ROOT_DIR"

find_build_tools() {
  local sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
  if [[ -z "$sdk" && -d "$HOME/Android/Sdk" ]]; then
    sdk="$HOME/Android/Sdk"
  elif [[ -z "$sdk" && -d "$HOME/Library/Android/sdk" ]]; then
    sdk="$HOME/Library/Android/sdk"
  elif [[ -z "$sdk" && -d "/opt/android-sdk" ]]; then
    sdk="/opt/android-sdk"
  fi
  if [[ -z "$sdk" || ! -d "$sdk/build-tools" ]]; then
    echo "ERROR: Android SDK build-tools not found. Set ANDROID_HOME or ANDROID_SDK_ROOT." >&2
    exit 1
  fi
  find "$sdk/build-tools" -maxdepth 1 -mindepth 1 -type d | sort -V | tail -n 1
}

prompt_secret() {
  local var_name="$1"
  local prompt_text="$2"
  local val="${!var_name:-}"
  if [[ -z "$val" ]]; then
    read -r -s -p "$prompt_text: " val
    echo ""
  fi
  if [[ -z "$val" ]]; then
    echo "ERROR: $var_name cannot be empty." >&2
    exit 1
  fi
  printf -v "$var_name" '%s' "$val"
  export "$var_name"
}

create_keystore() {
  local out_path="${1:-$HOME/vid4-release.jks}"
  if [[ -e "$out_path" ]]; then
    echo "ERROR: Refusing to overwrite existing file: $out_path" >&2
    exit 1
  fi
  local alias="${VID4_KEY_ALIAS:-}"
  if [[ -z "$alias" ]]; then
    read -r -p "Key alias [vid4]: " alias
    alias="${alias:-vid4}"
  fi
  export VID4_KEY_ALIAS="$alias"
  prompt_secret VID4_KEYSTORE_PASSWORD "New keystore password (min 6 chars)"
  if [[ -z "${VID4_KEY_PASSWORD:-}" ]]; then
    export VID4_KEY_PASSWORD="$VID4_KEYSTORE_PASSWORD"
  fi

  command -v keytool >/dev/null 2>&1 || { echo "ERROR: keytool not found (install JDK 17+)." >&2; exit 1; }
  mkdir -p "$(dirname "$out_path")"
  keytool -genkeypair -v \
    -keystore "$out_path" \
    -storetype PKCS12 \
    -alias "$VID4_KEY_ALIAS" \
    -keyalg RSA \
    -keysize 4096 \
    -validity 10000 \
    -storepass:env VID4_KEYSTORE_PASSWORD \
    -keypass:env VID4_KEY_PASSWORD \
    -dname "CN=Vid4.org, O=Vid4.org, C=IN"

  chmod 600 "$out_path"
  echo ""
  echo "Created keystore: $out_path (alias: $VID4_KEY_ALIAS)"
  echo "IMPORTANT: Back up this file and its password offline in two safe locations."
  echo "Losing it prevents publishing updates to org.vid4.player on Android / Play Store."
}

load_signing_inputs() {
  local ks="${VID4_KEYSTORE_PATH:-}"
  if [[ -z "$ks" ]]; then
    read -r -p "Path to keystore (.jks / .keystore): " ks
  fi
  if [[ ! -f "$ks" ]]; then
    echo "ERROR: Keystore file not found: $ks" >&2
    exit 1
  fi
  export VID4_KEYSTORE_PATH="$(cd "$(dirname "$ks")" && pwd)/$(basename "$ks")"

  local alias="${VID4_KEY_ALIAS:-}"
  if [[ -z "$alias" ]]; then
    read -r -p "Key alias [vid4]: " alias
    alias="${alias:-vid4}"
  fi
  export VID4_KEY_ALIAS="$alias"

  prompt_secret VID4_KEYSTORE_PASSWORD "Keystore password"
  if [[ -z "${VID4_KEY_PASSWORD:-}" ]]; then
    read -r -s -p "Key password (press Enter if same as keystore password): " kp
    echo ""
    export VID4_KEY_PASSWORD="${kp:-$VID4_KEYSTORE_PASSWORD}"
  fi
}

mode="${1:-}"
case "$mode" in
  --create-keystore)
    create_keystore "${2:-}"
    ;;
  --build)
    load_signing_inputs
    cd "$APP_DIR"
    flutter build apk --release --target-platform android-arm,android-arm64 --split-debug-info=build/app/outputs/symbols
    ln -f build/app/outputs/flutter-apk/app-release.apk build/app/outputs/flutter-apk/Vid4.org-release.apk
    BT="$(find_build_tools)"
    "$BT/apksigner" verify --verbose --print-certs build/app/outputs/flutter-apk/Vid4.org-release.apk
    ;;
  ""|-h|--help)
    sed -n '3,14p' "$0"
    ;;
  *)
    input_apk="$mode"
    if [[ ! -f "$input_apk" ]]; then
      echo "ERROR: APK not found: $input_apk" >&2
      exit 1
    fi
    load_signing_inputs
    BT="$(find_build_tools)"
    out_apk="${2:-${input_apk%.apk}-signed.apk}"
    tmp_aligned="$(mktemp "${TMPDIR:-/tmp}/vid4_aligned.XXXXXX.apk")"
    trap 'rm -f "$tmp_aligned"' EXIT

    "$BT/zipalign" -f -p 4 "$input_apk" "$tmp_aligned"
    "$BT/apksigner" sign \
      --ks "$VID4_KEYSTORE_PATH" \
      --ks-key-alias "$VID4_KEY_ALIAS" \
      --ks-pass env:VID4_KEYSTORE_PASSWORD \
      --key-pass env:VID4_KEY_PASSWORD \
      --v1-signing-enabled true \
      --v2-signing-enabled true \
      --v3-signing-enabled true \
      --out "$out_apk" \
      "$tmp_aligned"

    rm -f "${out_apk}.idsig"
    echo "=== Verification ==="
    "$BT/apksigner" verify --verbose --print-certs "$out_apk"
    echo ""
    echo "Signed APK ready: $out_apk"
    ;;
esac
