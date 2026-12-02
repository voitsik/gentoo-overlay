# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYPI_VERIFY_REPO=https://github.com/arviz-devs/arviz-base
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 optfeature pypi

DESCRIPTION="Core data handling and converters for ArviZ"
HOMEPAGE="
	https://python.arviz.org/projects/base/
	https://github.com/arviz-devs/arviz-base
	https://pypi.org/project/arviz-base/
"
SRC_URI+="
	test? (
		https://github.com/arviz-devs/arviz-base/archive/v${PV}.tar.gz
			-> ${P}.gh.tar.gz
	)
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/lazy-loader-0.4[${PYTHON_USEDEP}]
	>=dev-python/numpy-2[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-3.10[${PYTHON_USEDEP}]
	>=dev-python/xarray-2024.11.0[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/netcdf4[${PYTHON_USEDEP}]
		dev-python/pandas[${PYTHON_USEDEP}]
		dev-python/scipy[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_prepare_all() {
	if use test; then
		mv "${WORKDIR}/${P}/tests" . || die
	fi

	distutils-r1_python_prepare_all
}

pkg_postinst() {
	optfeature "loading NetCDF datasets" dev-python/netcdf4 dev-python/h5netcdf
}
