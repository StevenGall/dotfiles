#!/usr/bin/env bash

# Install packages with the right package manager for this Mac:
#   Apple Silicon -> Homebrew (brew-install.sh, then brew.sh)
#   Intel         -> MacPorts (ports.sh)
#
# Checks the hardware rather than `uname -m`, which reports x86_64 when the
# terminal runs under Rosetta on Apple Silicon.

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

if [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = "1" ]; then
	echo "Apple Silicon Mac: using Homebrew."
	if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
		./brew-install.sh
	fi
	eval "$(/opt/homebrew/bin/brew shellenv)"
	./brew.sh
else
	echo "Intel Mac: using MacPorts."
	./ports.sh
fi
