# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

DESCRIPTION="Simple terminal UI for git commands"
HOMEPAGE="https://github.com/jesseduffield/lazygit"
SRC_URI="https://github.com/jesseduffield/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
# Dependency licenses
LICENSE+=" Apache-2.0 BSD-2 BSD ISC MIT Unlicense"
SLOT="0"
KEYWORDS="~amd64"

IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="dev-vcs/git"
BDEPEND="
	>=dev-lang/go-1.27.0
	test? ( ${RDEPEND} )
"

DOCS=( {CODE-OF-CONDUCT,CONTRIBUTING,README}.md docs )

src_compile() {
	ego build -o "bin/${PN}" \
		-ldflags "-X main.version=${PV}"
}

src_test() {
	ego test -short ./...
}

src_install() {
	dobin "bin/${PN}"
	einstalldocs
}
