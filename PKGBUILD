# Maintainer: smigtech

_pkgname=sofka
pkgname=sofka-bin
pkgdesc="A Kubernetes TUI, reimagined in Rust (prebuilt binary)"
pkgver=0.44.0
pkgrel=1
arch=('x86_64' 'aarch64')
url="https://github.com/nklmilojevic/${_pkgname}"
license=('MIT OR Apache-2.0')
depends=('glibc' 'libgcc')
provides=("${_pkgname}=${pkgver}")
conflicts=("${_pkgname}")
# Upstream ships the binary already stripped.
options=('!strip' '!debug')
source_x86_64=("${url}/releases/download/v${pkgver}/${_pkgname}-v${pkgver}-x86_64-unknown-linux-gnu.tar.gz")
source_aarch64=("${url}/releases/download/v${pkgver}/${_pkgname}-v${pkgver}-aarch64-unknown-linux-gnu.tar.gz")
# Renovate updates each hash together with the tag in its trailing comment.
sha256sums_x86_64=('281be0bb0872917fddf3f5a07b4254e2197284262381a73cba05041ae45bc97b') # v0.44.0
sha256sums_aarch64=('59136e14634a25aa02be99a28aa576c57ac1e2e3ab3b681ca1e55b82fb5bf741') # v0.44.0

package() {
    install -Dm755 "${_pkgname}" "${pkgdir}/usr/bin/${_pkgname}"
    install -Dm644 -t "${pkgdir}/usr/share/licenses/${pkgname}/" \
        LICENSE-MIT LICENSE-APACHE THIRD-PARTY-LICENSES.txt RUST-LICENSES.html
}
