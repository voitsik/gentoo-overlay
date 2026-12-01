# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1

DESCRIPTION="Optimizing compiler for evaluating mathematical expressions"
HOMEPAGE="
	https://pytensor.readthedocs.io/
	https://github.com/pymc-devs/pytensor
	https://pypi.org/project/pytensor/
"
SRC_URI="
	https://github.com/pymc-devs/pytensor/archive/rel-${PV}.tar.gz
		-> ${P}.gh.tar.gz
"

S="${WORKDIR}/${PN}-rel-${PV}"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"
IUSE="jax"

RDEPEND="
	dev-python/filelock[${PYTHON_USEDEP}]
	>=dev-python/numba-0.58[${PYTHON_USEDEP}]
	<dev-python/numba-0.68.2[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.0[${PYTHON_USEDEP}]
	dev-python/scipy[${PYTHON_USEDEP}]
	>=dev-python/setuptools-59[${PYTHON_USEDEP}]
	jax? ( dev-python/jax[${PYTHON_USEDEP}] )
"
BDEPEND="
	dev-python/cython[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.0[${PYTHON_USEDEP}]
	dev-python/versioneer[${PYTHON_USEDEP}]
	test? ( dev-python/jax[${PYTHON_USEDEP}] )
"

PATCHES=( "${FILESDIR}/${P}-numba-0.68.1.patch" )

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	# Run against the staged package, including its compiled extensions.
	local testdir="${BUILD_DIR}/test"
	mkdir -p "${testdir}" || die
	cp -r conftest.py pyproject.toml tests "${testdir}/" || die
	cd "${testdir}" || die

	local -x OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
	local -x NUMBA_CPU_NAME=generic NUMBA_CPU_FEATURES=
	# conftest.py sets on_opt_error and on_shape_error for each run.
	local flags="base_compiledir=${testdir}/cache,gcc__cxxflags=-pipe"
	local common_tests=(
		tests/test_basic.py
		tests/test_config.py
		tests/compile/test_executor.py
		tests/graph/test_basic.py
		tests/scalar/test_basic.py
		tests/scan/test_basic.py
		tests/sparse/test_basic.py
		tests/tensor/test_basic.py
	)

	einfo "Running tests with flag: linker=cvm"
	PYTENSOR_FLAGS="${flags},linker=cvm" epytest "${common_tests[@]}"

	einfo "Running tests with flag: linker=numba"
	PYTENSOR_FLAGS="${flags},linker=numba" epytest "${common_tests[@]}"

	einfo "Running tests with flag: mode=FAST_COMPILE"
	PYTENSOR_FLAGS="${flags},mode=FAST_COMPILE" epytest "${common_tests[@]}"

	einfo "Running NUMBA link tests"
	PYTENSOR_FLAGS="${flags},linker=cvm" epytest \
		tests/link/numba/test_basic.py \
		tests/link/numba/test_blockwise.py \
		tests/link/numba/test_elemwise.py \
		tests/link/numba/test_shape.py

	einfo "Running tests with JAX backend"
	JAX_PLATFORMS=cpu PYTENSOR_FLAGS="${flags},linker=cvm" epytest \
		tests/link/jax/test_basic.py \
		tests/link/jax/test_blockwise.py \
		tests/link/jax/test_elemwise.py \
		tests/link/jax/test_shape.py
}
