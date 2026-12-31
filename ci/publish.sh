#!/usr/bin/env bash
# Pushes PKGBUILD and the given .SRCINFO to the AUR if either has changed.
set -euo pipefail

srcinfo=$1
remote=${AUR_REMOTE:-ssh://aur@aur.archlinux.org/sofka-bin.git}

if [[ -z "${AUR_SSH_KEY:-}" ]]; then
    echo "::error::AUR_SSH_KEY is not set"
    exit 1
fi

# Re-running an old job would otherwise put an old version back on the AUR.
head=$(git ls-remote origin refs/heads/main | cut -f1)
if [[ "$head" != "$(git rev-parse HEAD)" ]]; then
    echo "::notice::main has moved on, so its newer run will publish instead"
    exit 0
fi

# The AUR has short outages. Waits 15, 30, 60 and 120 seconds between tries.
retry() {
    local delay
    for delay in 15 30 60 120; do
        "$@" && return 0
        echo "Failed, retrying in ${delay}s"
        sleep "$delay"
    done
    "$@"
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(umask 077 && printf '%s\n' "$AUR_SSH_KEY" > "$work/key")
unset AUR_SSH_KEY
echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' > "$work/known_hosts"
export GIT_SSH_COMMAND="ssh -i $work/key -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$work/known_hosts -o ConnectTimeout=20"

retry git clone "$remote" "$work/aur"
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
retry git push origin HEAD:master
