# sofka-bin

AUR package for the prebuilt [sofka](https://github.com/nklmilojevic/sofka) binaries.

Renovate opens a PR for each upstream release, CI builds and runs the package in
a clean Arch container, and Renovate merges it if that passes. The merge to
`main` then publishes to the AUR. `.SRCINFO` is generated at publish time.

A daily run republishes if the AUR was down when a bump merged.

Publishing needs an `AUR_SSH_KEY` secret in the `aur` environment, holding an
ed25519 private key registered on the AUR account.
