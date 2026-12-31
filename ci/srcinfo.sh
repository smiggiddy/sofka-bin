#!/usr/bin/env bash
# Prints the .SRCINFO for ./PKGBUILD, using a fresh offline Arch container.
set -euo pipefail
"${CONTAINER:-docker}" run --rm --network none -v "$PWD/PKGBUILD:/PKGBUILD:ro" \
    docker.io/library/archlinux:base-devel bash -c '
        install -d -o nobody /build && cd /build && cp /PKGBUILD . &&
        runuser -u nobody -- makepkg --printsrcinfo'
