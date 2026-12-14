#!/bin/sh
# Build phase "Bundle environment file" of the app targets.
#
# Copies the environment file of the target (build setting APP_ENV_FILE, relative to the
# repository) into the app as AppEnvironment.json. When that file does not exist, as in a clone
# of the public repository, it copies Configs/env/example.json and prints a warning.
#
# It then writes the two URL schemes that depend on the file into the built Info.plist:
# the Google sign-in scheme (firebase_reversed_client_id) and the Firebase Auth scheme derived
# from firebase_app_id. Build settings are resolved before any build phase runs, so a setting
# generated here would only reach Info.plist one build later; the built Info.plist is edited
# instead, before the app is signed.

set -eu

ENV_FILE="${SRCROOT}/${APP_ENV_FILE:?build setting APP_ENV_FILE is not set}"
EXAMPLE_FILE="${SRCROOT}/Configs/env/example.json"

if [ ! -f "$ENV_FILE" ] && [ "${ACTION:-}" = "install" ]; then
    echo "error: ${APP_ENV_FILE} does not exist; an archive is not built from Configs/env/example.json" >&2
    exit 1
fi

if [ ! -f "$ENV_FILE" ]; then
    echo "warning: ${APP_ENV_FILE} does not exist; the app is built with Configs/env/example.json and has no working backend"
    ENV_FILE="$EXAMPLE_FILE"
fi

if ! /usr/bin/plutil -convert xml1 -o /dev/null "$ENV_FILE"; then
    echo "error: ${ENV_FILE} is not valid JSON" >&2
    exit 1
fi

DESTINATION="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/AppEnvironment.json"
mkdir -p "$(dirname "$DESTINATION")"
cp "$ENV_FILE" "$DESTINATION"

INFO_PLIST="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"

value() {
    /usr/bin/plutil -extract "$1" raw -o - "$ENV_FILE" 2>/dev/null || true
}

# Makes $2 the only URL scheme of the CFBundleURLTypes entry named $1.
set_url_scheme() {
    index=0
    while name="$(/usr/bin/plutil -extract "CFBundleURLTypes.${index}.CFBundleURLName" raw -o - "$INFO_PLIST" 2>/dev/null)"; do
        if [ "$name" = "$1" ]; then
            /usr/bin/plutil -replace "CFBundleURLTypes.${index}.CFBundleURLSchemes" -array "$INFO_PLIST"
            /usr/bin/plutil -insert "CFBundleURLTypes.${index}.CFBundleURLSchemes" -string "$2" -append "$INFO_PLIST"
            return 0
        fi
        index=$((index + 1))
    done
    echo "error: Info.plist has no CFBundleURLTypes entry named $1" >&2
    exit 1
}

REVERSED_CLIENT_ID="$(value firebase_reversed_client_id)"
FIREBASE_APP_ID="$(value firebase_app_id)"

if [ -z "$REVERSED_CLIENT_ID" ] || [ -z "$FIREBASE_APP_ID" ]; then
    echo "warning: firebase_reversed_client_id or firebase_app_id is not in the environment file; Google sign-in cannot return to the app"
    exit 0
fi

set_url_scheme "GoogleSignIn" "$REVERSED_CLIENT_ID"
set_url_scheme "FirebaseAuth" "app-$(printf '%s' "$FIREBASE_APP_ID" | tr ':' '-')"
