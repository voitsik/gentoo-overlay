# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="JAX is a Python library for accelerator-oriented array computation"
HOMEPAGE="
	https://pypi.org/project/jax/
	https://github.com/jax-ml/jax
"
SRC_URI="
	https://github.com/jax-ml/jax/archive/${PN}-v${PV}.tar.gz
		-> ${P}.gh.tar.gz
"
S="${WORKDIR}/${PN}-${PN}-v${PV}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	~dev-python/jaxlib-${PV}[${PYTHON_USEDEP}]
	>=dev-python/ml-dtypes-0.5.0[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.2[${PYTHON_USEDEP}]
	dev-python/opt-einsum[${PYTHON_USEDEP}]
	>=dev-python/scipy-1.15[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/absl-py[${PYTHON_USEDEP}]
		dev-python/cloudpickle[${PYTHON_USEDEP}]
		dev-python/flatbuffers[${PYTHON_USEDEP}]
		>=dev-python/mpmath-1.4.1[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( hypothesis pytest-xdist )
distutils_enable_tests pytest

python_compile() {
	JAX_RELEASE=1 distutils-r1_python_compile
}

python_test() {
	export PY_COLORS=1
	export JAX_NUM_GENERATED_CASES=1
	export JAX_ENABLE_X64=0
	export JAX_ENABLE_CUSTOM_PRNG=0
	export JAX_THREEFRY_PARTITIONABLE=0
	export JAX_SKIP_SLOW_TESTS=1
	export JAX_ENABLE_CHECKS=1

	epytest -n 4 --maxfail=20 tests examples
}
