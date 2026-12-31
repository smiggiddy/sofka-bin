#!/usr/bin/env bash
# Pushes PKGBUILD and the given .SRCINFO to the AUR if either has changed.
set -euo pipefail

srcinfo=$1
if [[ -z "${AUR_SSH_KEY:-}" ]]; then
    echo "::warning::AUR_SSH_KEY is not set, so nothing was published"
    exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(umask 077 && printf '%s\n' "$AUR_SSH_KEY" > "$work/key")
echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' > "$work/known_hosts"
export GIT_SSH_COMMAND="ssh -i $work/key -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$work/known_hosts"

git clone ssh://aur@aur.archlinux.org/sofka-bin.git "$work/aur"
cp PKGBUILD "$work/aur/PKGBUILD"
cp "$srcinfo" "$work/aur/.SRCINFO"
cd "$work/aur"
git add PKGBUILD .SRCINFO
if git diff --cached --quiet; then
    echo "AUR is already up to date"
    exit 0
fi

version=$(sed -n 's/^\tpkgver = //p' .SRCINFO)-$(sed -n 's/^\tpkgrel = //p' .SRCINFO)
git -c user.name=smigtech -c user.email=89040888+smiggiddy@users.noreply.github.com \
    commit -m "Update to ${version}"
git push origin HEAD:master
