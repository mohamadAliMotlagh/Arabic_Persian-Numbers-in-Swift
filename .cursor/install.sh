#!/usr/bin/env bash
#
# Idempotent Cloud Agent setup for this Swift repository.
#
# Installs the Swift toolchain via Swiftly (the official toolchain manager) and
# exposes swift/swiftc on PATH for every kind of shell (login, non-login and
# non-interactive). Safe to run repeatedly.
set -euo pipefail

SWIFTLY_HOME="${SWIFTLY_HOME_DIR:-$HOME/.local/share/swiftly}"

# 1. System packages required by the Swift toolchain on Ubuntu 24.04.
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    binutils \
    curl \
    git \
    gnupg2 \
    libcurl4-openssl-dev \
    libgcc-13-dev \
    libpython3-dev \
    libstdc++-13-dev \
    libxml2-dev \
    libncurses-dev \
    libz3-dev \
    pkg-config \
    zlib1g-dev

# 2. Install Swiftly and the latest stable Swift toolchain if not already present.
if [ ! -x "$SWIFTLY_HOME/bin/swiftly" ]; then
    tmp="$(mktemp -d)"
    curl -fsSL "https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz" \
        -o "$tmp/swiftly.tar.gz"
    tar -C "$tmp" -zxf "$tmp/swiftly.tar.gz"
    "$tmp/swiftly" init --assume-yes
    rm -rf "$tmp"
fi

# shellcheck source=/dev/null
. "$SWIFTLY_HOME/env.sh"

# 3. Ensure a Swift toolchain is actually installed and in use (covers the case
#    where Swiftly exists but no toolchain was installed yet).
if ! swiftly use --print-location >/dev/null 2>&1 \
    || [ ! -x "$(swiftly use --print-location)/usr/bin/swift" ]; then
    swiftly install latest --use
fi

# 4. Link the in-use toolchain's binaries into /usr/local/bin so that swift and
#    swiftc resolve in every shell without needing to source env.sh first.
toolchain_bin="$(swiftly use --print-location)/usr/bin"
for tool in swift swiftc; do
    sudo ln -sf "$toolchain_bin/$tool" "/usr/local/bin/$tool"
done

echo "Swift toolchain ready:"
swift --version
swiftc --version
