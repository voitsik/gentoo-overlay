# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop go-module xdg

DESCRIPTION="Qt based cross-platform GUI proxy configuration manager"
HOMEPAGE="https://github.com/throneproj/Throne"
SRC_URI="
	https://github.com/throneproj/Throne/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	https://gitlab.com/api/v4/projects/69517529/packages/generic/${PN}/${PV}/${P}-deps.tar.xz
"

# The first line is for the C++ code, the second line is for the Go module
LICENSE="
	GPL-3+ MIT OFL-1.1
	0BSD Apache-2.0 BSD CC0-1.0 ISC LGPL-3-with-linking-exception MIT MPL-2.0 Unlicense
"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qtbase:6[X,dbus,network,ssl,widgets]
	media-libs/quirc:=
	x11-libs/libxcb
"
DEPEND="
	${RDEPEND}
	x11-base/xorg-proto
"
BDEPEND="
	dev-go/protobuf-go
	dev-go/protoc-gen-go-grpc
	>=dev-lang/go-1.27.0
	dev-libs/protobuf:=[protoc(+)]
	dev-qt/qttools:6[linguist]
"

PATCHES=(
	"${FILESDIR}/${PN}-1.4.2-dont-treat-warnings-as-errors.patch"
	"${FILESDIR}/${PN}-1.4.2-use-system-quirc.patch"
)

src_unpack() {
	# The vendor tarball is unpacked to `${S}/core`, but `go-module_src_unpack`
	# requires the `vendor` directory to be present at `${S}/vendor`
	mkdir -p "${S}/vendor" || die

	go-module_src_unpack
}

src_prepare() {
	rm -r 3rdparty/quirc || die

	sed '/^cmake_minimum_required/ s/(.*)/(VERSION 3.10)/' \
		-i 3rdparty/SQLiteCpp/CMakeLists.txt || die

	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DINPUT_VERSION="${PV}"
		-DNKR_PACKAGE=true
	)

	cmake_src_configure
}

src_compile() {
	cmake_src_compile

	cd "${S}/core" || die

	pushd gen || die
	protoc -I . --go_out=. --go-grpc_out=. libcore.proto || die
	popd || die

	local version_singbox
	version_singbox=$(ego list -m -f '{{.Version}}' github.com/sagernet/sing-box) || die
	ego build \
		-trimpath -ldflags "-checklinkname=0 \
		-X 'github.com/sagernet/sing-box/constant.Version=${version_singbox}' \
		-X 'runtime.godebugDefault=multipathtcp=0,tlsdemote256ecc=0'" \
		-tags "with_clash_api,with_gvisor,with_quic,with_wireguard,with_utls,with_dhcp,with_tailscale,with_openvpn,with_openconnect,with_ikev2,badlinkname,tfogo_checklinkname0"
}

src_install() {
	exeinto /usr/lib/Throne
	doexe "${BUILD_DIR}/Throne"
	doexe core/ThroneCore

	dosym -r /usr/lib/Throne/Throne /usr/bin/Throne

	doicon -s 512 res/public/Throne.png
	domenu "${FILESDIR}/Throne.desktop"
}
