# Developer tasks. `make` or `make help` lists them.
# Each target is a thin call of a script in Scripts/ or of the xcodebuild command in README.md.

.DEFAULT_GOAL := help

PROJECT := dualityvpn.xcodeproj
SCHEME := dualityvpn
TEST_SCHEME := dualityvpnTests
# Name of an installed iOS simulator, for `make test`: make test SIMULATOR='iPhone 17'
SIMULATOR ?=

.PHONY: help setup fetch localizations build build-mac test clean

help: ## List the targets
	@awk 'BEGIN { FS = ":.*## " } /^[a-z][a-z-]*:.*## / { printf "  %-14s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

setup: fetch ## Prepare a fresh clone for a build: files in deps/downloads.lock, config submodule, generated files
	@if [ -f .gitmodules ]; then \
		git submodule update --init \
			|| echo "warning: the config submodule was not checked out; the build uses the committed strings and the stand-in constants"; \
	fi
	Scripts/generate_localizations.sh

fetch: ## Put in place what deps/downloads.lock lists: geo databases, artwork and product catalogue, or the stand-ins
	deps/fetch.sh

localizations: ## Regenerate strings and product constants (from catalog/, or the stand-in) with the config submodule
	Scripts/generate_localizations.sh

build: ## Build the app for the iOS Simulator, unsigned (a compile check)
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) \
		-sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build

build-mac: ## Build the app for macOS, unsigned
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) \
		-destination 'platform=macOS' -configuration Debug CODE_SIGNING_ALLOWED=NO build

test: ## Run the unit tests: make test SIMULATOR='<a simulator you have>'
	@if [ -z "$(SIMULATOR)" ]; then \
		echo "error: name a simulator: make test SIMULATOR='iPhone 17' (list them with: xcrun simctl list devices available)" >&2; \
		exit 1; \
	fi
	xcodebuild test -project $(PROJECT) -scheme $(TEST_SCHEME) \
		-destination 'platform=iOS Simulator,name=$(SIMULATOR)'

clean: ## Remove the build products of the app scheme
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) clean
