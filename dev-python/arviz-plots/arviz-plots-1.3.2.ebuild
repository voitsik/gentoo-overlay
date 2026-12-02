# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYPI_VERIFY_REPO=https://github.com/arviz-devs/arviz-plots
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Composable plots for Bayesian workflows with ArviZ"
HOMEPAGE="
	https://python.arviz.org/projects/plots/
	https://github.com/arviz-devs/arviz-plots
	https://pypi.org/project/arviz-plots/
"
SRC_URI+="
	test? (
		https://github.com/arviz-devs/arviz-plots/archive/v${PV}.tar.gz
			-> ${P}.gh.tar.gz
	)
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+matplotlib plotly"

RDEPEND="
	>=dev-python/arviz-base-1.3.1[${PYTHON_USEDEP}]
	<dev-python/arviz-base-1.4.0[${PYTHON_USEDEP}]
	>=dev-python/arviz-stats-1.3.3[xarray,${PYTHON_USEDEP}]
	<dev-python/arviz-stats-1.4.0[${PYTHON_USEDEP}]
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/scipy[${PYTHON_USEDEP}]
	dev-python/xarray[${PYTHON_USEDEP}]
	matplotlib? ( >=dev-python/matplotlib-3.9[${PYTHON_USEDEP}] )
	plotly? (
		>=dev-python/plotly-5.19[${PYTHON_USEDEP}]
		dev-python/webcolors[${PYTHON_USEDEP}]
	)
"
BDEPEND="
	test? ( dev-python/netcdf4[${PYTHON_USEDEP}] )
"

EPYTEST_PLUGINS=( hypothesis )
distutils_enable_tests pytest

python_prepare_all() {
	if use test; then
		mv "${WORKDIR}/${P}/tests" . || die
		eapply "${FILESDIR}/${P}-test-backends.patch"
	fi

	distutils-r1_python_prepare_all
}

python_test() {
	local -x MPLBACKEND=Agg
	local EPYTEST_IGNORE=()
	local pytest_args=( --skip-bokeh )

	if ! use matplotlib; then
		EPYTEST_IGNORE+=( tests/test_matplotlib.py )
		pytest_args+=( --skip-mpl )
	fi
	if ! use plotly; then
		EPYTEST_IGNORE+=( tests/test_plotly.py )
		pytest_args+=( --skip-plotly )
	fi

	epytest "${pytest_args[@]}"
}
