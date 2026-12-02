# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYPI_VERIFY_REPO=https://github.com/arviz-devs/arviz
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Unified ArviZ namespace for Bayesian analysis and visualization"
HOMEPAGE="
	https://python.arviz.org/
	https://github.com/arviz-devs/arviz
	https://pypi.org/project/arviz/
"
SRC_URI+="
	test? (
		https://raw.githubusercontent.com/arviz-devs/arviz/v${PV}/tests/test_namespace.py
			-> ${P}-test_namespace.py
	)
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/arviz-base-1.3.0[${PYTHON_USEDEP}]
	<dev-python/arviz-base-1.4.0[${PYTHON_USEDEP}]
	>=dev-python/arviz-plots-1.3.0[${PYTHON_USEDEP}]
	<dev-python/arviz-plots-1.4.0[${PYTHON_USEDEP}]
	>=dev-python/arviz-stats-1.3.0[xarray,${PYTHON_USEDEP}]
	<dev-python/arviz-stats-1.4.0[${PYTHON_USEDEP}]
	dev-python/xarray[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_prepare_all() {
	if use test; then
		mkdir tests || die
		cp "${DISTDIR}/${P}-test_namespace.py" tests/test_namespace.py || die
		eapply "${FILESDIR}/${P}-test-namespace.patch"
	fi

	distutils-r1_python_prepare_all
}
