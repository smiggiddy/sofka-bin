#!/usr/bin/env bash
# Runs as root in a disposable archlinux:base-devel container, with the repo
# mounted read-only at /repo. It runs upstream's binary, so it must never share
# a job with the AUR key.
set -euo pipefail

pacman -Syu --noconfirm --needed namcap
useradd -m builder
install -d -o builder /build
install -o builder -m644 /repo/PKGBUILD /build/PKGBUILD
cd /build
as_builder() { runuser -u builder -- "$@"; }

# Checks the hashes of both architectures, not just the one built here.
printf 'source /etc/makepkg.conf\nCARCH=aarch64\n' > /tmp/makepkg-aarch64.conf
as_builder makepkg --verifysource --config /tmp/makepkg-aarch64.conf
as_builder makepkg --cleanbuild --noconfirm
as_builder makepkg --printsrcinfo > .SRCINFO

namcap PKGBUILD ./*.pkg.tar.*
pacman -U --noconfirm ./*.pkg.tar.*

# The packaged binary must run and report the version we claim to ship.
pkgver=$(sed -n 's/^\tpkgver = //p' .SRCINFO)
reported=$(sofka --version)
echo "sofka --version: ${reported}"
grep -qwF -- "${pkgver}" <<<"${reported}"
