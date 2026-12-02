# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYPI_VERIFY_REPO=https://github.com/arviz-devs/arviz-stats
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Statistical computation and diagnostics for ArviZ"
HOMEPAGE="
	https://python.arviz.org/projects/stats/
	https://github.com/arviz-devs/arviz-stats
	https://pypi.org/project/arviz-stats/
"
SRC_URI+="
	test? (
		https://github.com/arviz-devs/arviz-stats/archive/v${PV}.tar.gz
			-> ${P}.gh.tar.gz
	)
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+xarray"

RDEPEND="
	>=dev-python/numpy-2[${PYTHON_USEDEP}]
	>=dev-python/scipy-1.13[${PYTHON_USEDEP}]
	xarray? (
		>=dev-python/arviz-base-1.3.1[${PYTHON_USEDEP}]
		<dev-python/arviz-base-1.4.0[${PYTHON_USEDEP}]
		dev-python/pandas[${PYTHON_USEDEP}]
		>=dev-python/xarray-2024.11.0[${PYTHON_USEDEP}]
		dev-python/xarray-einstats[${PYTHON_USEDEP}]
	)
"
BDEPEND="
	test? (
		xarray? (
			dev-python/jinja2[${PYTHON_USEDEP}]
			dev-python/netcdf4[${PYTHON_USEDEP}]
		)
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

python_test() {
	if use xarray; then
		local EPYTEST_IGNORE=(
			# Optional Numba backend requires einops.
			tests/numba
			# Upstream's full test suite requires PyMC 6 or newer.
			tests/loo/test_loo_moment_matching_helpers.py
			tests/loo/test_loo_subsample_helpers.py
		)
		local EPYTEST_DESELECT=(
			# Optional JAX integration.
			tests/loo/test_loo.py::test_loo_jax_arrays
		)
		epytest
	else
		epytest tests/test_minimal.py tests/base/test_{circular_utils,core,density,stats_utils}.py
	fi
}
