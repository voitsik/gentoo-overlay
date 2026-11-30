# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=standalone
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="support library for JAX"
HOMEPAGE="
	https://pypi.org/project/jaxlib/
	https://github.com/jax-ml/jax/tree/main/jaxlib
"
SRC_URI="
	python_targets_python3_12? ( $(pypi_wheel_url "${PN}" "${PV}" cp312 cp312-manylinux_2_27_x86_64) )
	python_targets_python3_13? ( $(pypi_wheel_url "${PN}" "${PV}" cp313 cp313-manylinux_2_27_x86_64) )
	python_targets_python3_14? ( $(pypi_wheel_url "${PN}" "${PV}" cp314 cp314-manylinux_2_27_x86_64) )
"
S=${WORKDIR}

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="-* ~amd64"

RDEPEND="
	>=dev-python/ml-dtypes-0.5.0[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.0[${PYTHON_USEDEP}]
	>=dev-python/scipy-1.14[${PYTHON_USEDEP}]
	>=sys-libs/glibc-2.27
"

QA_PREBUILT="usr/lib*/python3.*/site-packages/jaxlib/*.so"

src_unpack() {
	if [[ ${PKGBUMPING} == ${PVR} ]]; then
		# One wheel suffices for inspecting the upstream metadata.
		unzip "${DISTDIR}/${A%% *}" || die
	fi
}

python_compile() {
	local abi=cp${EPYTHON#python}
	abi=${abi/.}

	distutils_wheel_install "${BUILD_DIR}/install" \
		"${DISTDIR}/$(pypi_wheel_name "${PN}" "${PV}" "${abi}" "${abi}-manylinux_2_27_x86_64")"
}
