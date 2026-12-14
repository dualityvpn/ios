#!/bin/sh
# Generates, with the generator of the config repository (the `config` git submodule):
#   - Sources/App/Resources/Strings/{locale}.lproj/Localizable.strings
#   - Packages/SubscriptionService/Sources/SubscriptionService/Generated/DualityConfig.swift
#     (product ids, data pack sizes, trials, device counts, referral rewards, paywall placements),
#     from the product catalogue in catalog/. Not in git.
#   - deps/placeholders/<the same path>/DualityConfig.swift: the stand-in of that file, from the
#     example catalogue of the config repository. In git.
#
#   Scripts/generate_localizations.sh                 (or `make localizations`)
#   Scripts/generate_localizations.sh --require-real  fail without the real catalogue (archives)
#
# Called by the build phase "SwiftGen" of the app targets (with --require-real for an archive),
# by ci_scripts/ci_post_clone.sh after deps/fetch.sh, and by `make setup`.
#
# The catalogue (products.json, plans.json, paywalls.json) is the operator's: deps/fetch.sh
# copies it into catalog/ from the private assets repository. Without access to that repository
# there is no catalog/ and DualityConfig.swift is the stand-in, which deps/fetch.sh copies
# from deps/placeholders/ (as it does the artwork) and this script copies too when it is missing.
# A catalog/ left from an earlier fetch is used until it is deleted.
#
# Requirements for generating (otherwise the files in place are kept, with a warning):
#   - Python 3.10 or later: PYTHON, else the first of python3, python3.1x, Homebrew's python3
#   - a checkout of the config repository: the `config` submodule
#       (git submodule update --init), or the directory DUALITY_CONFIG_DIR names
# With --require-real both are required, catalog/ must be there, and the script fails when it
# had to change DualityConfig.swift: that file belongs to a package compiled before the build
# phase runs, so the archive would hold the previous content. Run it again after this script.

set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)

REQUIRE_REAL=0
[ "${1:-}" = "--require-real" ] && REQUIRE_REAL=1

CONFIG_DIR="${DUALITY_CONFIG_DIR:-$REPO_ROOT/config}"
CATALOG_DIR="$REPO_ROOT/catalog"
STRINGS_DEST="$REPO_ROOT/Sources/App/Resources/Strings"
CONFIG_SWIFT="DualityConfig.swift"
CONFIG_SWIFT_PATH="Packages/SubscriptionService/Sources/SubscriptionService/Generated/$CONFIG_SWIFT"
CONFIG_SWIFT_DEST="$REPO_ROOT/$CONFIG_SWIFT_PATH"
STAND_IN="$REPO_ROOT/deps/placeholders/$CONFIG_SWIFT_PATH"

fail() {
    echo "error: $1" >&2
    exit 1
}

# Copies $1 to $2 when they differ; an unchanged file keeps its timestamp, so nothing is rebuilt.
# Prints the name of the file when it was written.
put_in_place() {
    if ! cmp -s "$1" "$2"; then
        mkdir -p "$(dirname "$2")"
        cp "$1" "$2"
        echo "${2#"$REPO_ROOT"/} updated."
    fi
}

has_catalog() {
    [ -f "$CATALOG_DIR/products.json" ] && [ -f "$CATALOG_DIR/plans.json" ] && [ -f "$CATALOG_DIR/paywalls.json" ]
}

# The first Python 3.10+ found. An Xcode build phase has a short PATH, so Homebrew's
# locations are tried too.
find_python() {
    for candidate in "${PYTHON:-}" python3 python3.13 python3.12 python3.11 python3.10 \
        /opt/homebrew/bin/python3 /usr/local/bin/python3; do
        [ -n "$candidate" ] || continue
        found=$(command -v "$candidate" 2>/dev/null) || continue
        if "$found" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then
            echo "$found"
            return 0
        fi
    done
    return 1
}

# Without the generator: keep what is in place, put the stand-in where there is no file.
keep_in_place() {
    reason="$1"
    if [ "$REQUIRE_REAL" = "1" ]; then
        fail "$reason; an archive needs $CONFIG_SWIFT generated from catalog/ (README, \"Strings and product constants\")"
    fi
    echo "warning: $reason; skipping generation, the .strings in place are used."
    if [ ! -f "$CONFIG_SWIFT_DEST" ]; then
        put_in_place "$STAND_IN" "$CONFIG_SWIFT_DEST"
    elif has_catalog && cmp -s "$STAND_IN" "$CONFIG_SWIFT_DEST"; then
        echo "warning: catalog/ is there but $CONFIG_SWIFT is still the stand-in; generate it with a config checkout and Python 3.10+."
    fi
    exit 0
}

if [ "$REQUIRE_REAL" = "1" ] && ! has_catalog; then
    fail "catalog/ does not hold the product catalogue; run deps/fetch.sh --require-real first (it needs the private assets)"
fi

PYTHON_BIN=$(find_python) || keep_in_place "no Python 3.10 or later found (set PYTHON)"
[ -f "$CONFIG_DIR/duality_config/tools/generate.py" ] \
    || keep_in_place "no config checkout at $CONFIG_DIR (git submodule update --init, or DUALITY_CONFIG_DIR)"

TMP_OUT=$(mktemp -d "${TMPDIR:-/tmp}/duality-l10n.XXXXXX")
trap 'rm -rf "$TMP_OUT"' EXIT

# One run per catalogue: the example one gives the stand-in, the real one (when there is one)
# the constants of the app. The strings do not depend on the catalogue.
echo "Generating from $CONFIG_DIR: the stand-in constants (example catalogue)"
DUALITY_CONFIG_CATALOG="$CONFIG_DIR/examples/minimal" PYTHONPATH="$CONFIG_DIR" \
    "$PYTHON_BIN" -m duality_config.tools.generate --platforms ios --output-dir "$TMP_OUT/example" >/dev/null \
    || fail "the generator failed on the example catalogue"
put_in_place "$TMP_OUT/example/$CONFIG_SWIFT" "$STAND_IN"

if has_catalog; then
    echo "Generating from $CONFIG_DIR: strings and constants (catalogue in catalog/)"
    DUALITY_CONFIG_CATALOG="$CATALOG_DIR" PYTHONPATH="$CONFIG_DIR" \
        "$PYTHON_BIN" -m duality_config.tools.generate --platforms ios --require-own-catalog \
        --output-dir "$TMP_OUT/app" >/dev/null \
        || fail "the generator failed on catalog/"
    GENERATED="$TMP_OUT/app"
else
    echo "warning: no catalog/ (no access to the private assets); $CONFIG_SWIFT is the stand-in."
    GENERATED="$TMP_OUT/example"
fi

# Each generated {locale}.lproj/Localizable.strings goes into the app resources, only for the
# locales already in the repository (a new .lproj would not be registered in the project).
COPIED=0
for LPROJ in "$GENERATED"/*.lproj; do
    [ -d "$LPROJ" ] || continue
    LOCALE_DIR=$(basename "$LPROJ")
    if [ -d "$STRINGS_DEST/$LOCALE_DIR" ]; then
        cp "$LPROJ/Localizable.strings" "$STRINGS_DEST/$LOCALE_DIR/Localizable.strings"
        COPIED=$((COPIED + 1))
    else
        echo "note: skipping $LOCALE_DIR (no matching .lproj in repo)"
    fi
done
echo "Localizations updated: $COPIED locale(s)."

BEFORE=$(cat "$CONFIG_SWIFT_DEST" 2>/dev/null || true)
put_in_place "$GENERATED/$CONFIG_SWIFT" "$CONFIG_SWIFT_DEST"
# Only inside an Xcode build phase (ACTION is set there): by then the package is compiled. Before
# the build, as in ci_post_clone.sh, writing the file is the purpose of the run.
if [ "$REQUIRE_REAL" = "1" ] && [ -n "${ACTION:-}" ] && [ "$BEFORE" != "$(cat "$CONFIG_SWIFT_DEST")" ]; then
    fail "$CONFIG_SWIFT was out of date and is now generated from catalog/; the package was already compiled with the old one, so archive again"
fi
