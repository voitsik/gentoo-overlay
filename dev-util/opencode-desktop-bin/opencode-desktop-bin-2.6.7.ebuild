# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature unpacker wrapper xdg

DESCRIPTION="Desktop application for the OpenCode AI coding agent"
HOMEPAGE="https://opencode.ai https://github.com/anomalyco/opencode"
SRC_URI="
	amd64? ( https://opencode.ai/files/bin/${PV}/opencode-desktop-linux-amd64.deb -> ${P}-amd64.deb )
	arm64? ( https://opencode.ai/files/bin/${PV}/opencode-desktop-linux-arm64.deb -> ${P}-arm64.deb )
"
S="${WORKDIR}"

LICENSE="
	0BSD Apache-2.0 Apache-2.0-with-LLVM-exceptions BitstreamVera Boost-1.0 BSD BSD-2
	BZIP2 CC-BY-4.0 CC0-1.0 CDLA-Permissive-2.0 ISC MIT MPL-2.0 OFL-1.1
	Unicode-3.0 Unlicense ZLIB
"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="strip"

# Rune loads its graphics and input libraries at runtime.
RDEPEND="
	dev-libs/glib:2
	dev-libs/icu
	dev-libs/openssl
	dev-libs/wayland
	dev-vcs/git
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/libglvnd
	media-libs/vulkan-loader
	sys-apps/dbus
	>=sys-libs/glibc-2.30
	x11-libs/libX11
	x11-libs/libxcb[xkb]
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/libxkbcommon[X]
	x11-libs/libXrandr
	x11-misc/xdg-utils
"
# Additional dependencies of the on-demand browser and office engines.
RDEPEND+="
	app-accessibility/at-spi2-core:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/mesa[opengl]
	net-print/cups
	x11-libs/cairo
	x11-libs/libdrm
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXfixes
	x11-libs/pango
"

QA_PREBUILT="
	opt/OpenCode/ai.opencode
	opt/OpenCode/opencode-cli
"

src_unpack() {
	unpack_deb "${P}-${ARCH}.deb"
}

src_prepare() {
	default
	sed -i "s|^Exec=/usr/bin/opencode |Exec=${EPREFIX}/usr/bin/opencode-desktop |" \
		usr/share/applications/*.desktop || die
}

src_install() {
	# Rune looks for the bundled CLI and its version next to the executable.
	exeinto /opt/OpenCode
	newexe usr/bin/opencode ai.opencode
	doexe usr/share/opencode/opencode-cli
	insinto /opt/OpenCode
	doins usr/share/opencode/opencode-cli.version
	make_wrapper opencode-desktop "env OPENCODE_DISABLE_AUTOUPDATE=1 ${EPREFIX}/opt/OpenCode/ai.opencode"

	domenu usr/share/applications/*.desktop
	insinto /usr/share
	doins -r usr/share/icons
	dodoc usr/share/doc/opencode/{LICENSE,THIRD_PARTY_NOTICES.md}

	# For systems where AppArmor restricts unprivileged user namespaces.
	docinto examples
	newdoc usr/share/opencode/apparmor-profile opencode-rune-browser-engine
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "keyring integration" virtual/secret-service
	optfeature "media playback" "media-libs/gst-plugins-base media-libs/gst-plugins-good"
	optfeature "additional media codecs" media-plugins/gst-plugins-libav
	optfeature "PulseAudio support" media-libs/libpulse
}
