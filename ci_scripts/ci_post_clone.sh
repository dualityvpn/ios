#!/bin/sh
# Xcode Cloud runs this script after it clones the repository.
#
# It writes the environment files, which are not in the repository, from secret environment
# variables of the workflow:
#
#   ENV_PROD_JSON -> Configs/env/prod.json  (targets Duality VPN, Duality VPN dmg)
#   ENV_DEV_JSON  -> Configs/env/dev.json   (target Duality VPN dev)
#
# A variable holds the whole file, either as JSON on one line or as base64 of the file.
# The keys are listed in README.md.
#
# A workflow that archives must have ENV_PROD_JSON; the script fails otherwise. Other actions
# (build, test, analyze) continue, and the app is built with Configs/env/example.json.
#
# It then puts in place everything listed in deps/downloads.lock with deps/fetch.sh: the geo
# databases, and the illustrations, the app icon and the product catalogue from the private
# assets repository, which it clones from the secret environment variable ASSETS_REPO_URL. A
# workflow that archives must have it; other actions continue with the stand-ins from
# deps/placeholders/.
#
# Last, Scripts/generate_localizations.sh generates the strings and the product constants
# (DualityConfig.swift) from that catalogue, before anything is compiled. It needs the `config`
# submodule: Xcode Cloud checks it out when it has access to the config repository; if it did
# not, it is checked out here, with the secret environment variable DUALITY_CONFIG_TOKEN (a
# read-only token for that repository) when it is set. It needs Python 3.10 or later: when the
# image has none, Homebrew installs one. A workflow that archives stops when the constants cannot
# be generated from the real catalogue; other actions continue with the stand-in constants.

set -eu

REPOSITORY="${CI_PRIMARY_REPOSITORY_PATH:-$(cd "$(dirname "$0")/.." && pwd)}"

# Writes the content of variable $1 to file $2. Returns 1 when the variable is not set.
write_env_file() {
    content="$(printenv "$1" || true)"
    if [ -z "$content" ]; then
        return 1
    fi

    umask 077
    case "$content" in
        "{"*) printf '%s\n' "$content" > "$2" ;;
        *)
            if ! printf '%s' "$content" | /usr/bin/base64 -D > "$2" 2>/dev/null; then
                rm -f "$2"
                echo "error: $1 is neither JSON nor base64" >&2
                exit 1
            fi
            ;;
    esac

    if ! /usr/bin/plutil -convert xml1 -o /dev/null "$2" 2>/dev/null; then
        rm -f "$2"
        echo "error: $1 does not hold valid JSON" >&2
        exit 1
    fi

    echo "Wrote ${2#"$REPOSITORY"/} from $1"
}

if ! write_env_file ENV_PROD_JSON "$REPOSITORY/Configs/env/prod.json"; then
    if [ "${CI_XCODEBUILD_ACTION:-}" = "archive" ]; then
        echo "error: this workflow archives the app and the secret environment variable ENV_PROD_JSON is not set" >&2
        echo "error: add it to the workflow in Xcode Cloud (Environment, marked Secret): the content of Configs/env/prod.json, keys in README.md" >&2
        exit 1
    fi
    echo "warning: ENV_PROD_JSON is not set; Configs/env/prod.json is not written and the app is built with Configs/env/example.json"
fi

if ! write_env_file ENV_DEV_JSON "$REPOSITORY/Configs/env/dev.json"; then
    echo "note: ENV_DEV_JSON is not set; Configs/env/dev.json is not written"
fi

if [ "${CI_XCODEBUILD_ACTION:-}" = "archive" ]; then
    REQUIRE_REAL="--require-real"
else
    REQUIRE_REAL=""
fi

# shellcheck disable=SC2086  # an empty REQUIRE_REAL is no argument
"$REPOSITORY/deps/fetch.sh" $REQUIRE_REAL

if [ ! -f "$REPOSITORY/config/duality_config/tools/generate.py" ]; then
    if [ -n "${DUALITY_CONFIG_TOKEN:-}" ]; then
        # The token is given to this one git command and not written to any git config.
        GIT_TERMINAL_PROMPT=0 GIT_CONFIG_COUNT=1 \
            GIT_CONFIG_KEY_0="url.https://x-access-token:${DUALITY_CONFIG_TOKEN}@github.com/.insteadOf" \
            GIT_CONFIG_VALUE_0="https://github.com/" \
            git -C "$REPOSITORY" submodule update --init config
    else
        GIT_TERMINAL_PROMPT=0 git -C "$REPOSITORY" submodule update --init config \
            || echo "warning: the config submodule was not checked out and DUALITY_CONFIG_TOKEN is not set"
    fi
fi

if [ -d "$REPOSITORY/catalog" ] && ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null \
    && command -v brew >/dev/null 2>&1; then
    brew install --quiet python3
fi

# shellcheck disable=SC2086
"$REPOSITORY/Scripts/generate_localizations.sh" $REQUIRE_REAL
