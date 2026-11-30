# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="pytest fixture for benchmarking code"
HOMEPAGE="
	https://github.com/ionelmc/pytest-benchmark
	https://pypi.org/project/pytest-benchmark/
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/py-cpuinfo-9[${PYTHON_USEDEP}]
	>=dev-python/pytest-8.1[${PYTHON_USEDEP}]
"
BDEPEND="
	>=dev-python/setuptools-80[${PYTHON_USEDEP}]
	test? (
		>=dev-python/freezegun-1.5.5[${PYTHON_USEDEP}]
		dev-python/pygal[${PYTHON_USEDEP}]
		dev-vcs/git
	)
"

EPYTEST_PLUGINS=( pytest-benchmark pytest-xdist )
EPYTEST_PLUGIN_LOAD_VIA_ENV=1
distutils_enable_tests pytest

EPYTEST_IGNORE=(
	# Requires a running Elasticsearch service.
	tests/test_elasticsearch_storage.py
	# Requires aspectlib.
	tests/test_with_weaver.py
)
EPYTEST_DESELECT=(
	# Requires aspectlib.
	tests/test_with_testcase.py::TerribleTerribleWayToWritePatchTests
)

python_prepare_all() {
	sed -i -e '/nbmake/d' pytest.ini || die
	# Gentoo's py-cpuinfo provides the get_cpu_info() API used here.
	sed -i -e 's/"py-cpuinfo2>=10.1"/"py-cpuinfo>=9"/' pyproject.toml || die

	distutils-r1_python_prepare_all
}

python_test() {
	local -x COLUMNS=80
	local -x PYTHONUNBUFFERED=yes
	local -x LC_ALL=C.UTF-8
	local -x GIT_CONFIG_COUNT=1
	local -x GIT_CONFIG_KEY_0=init.defaultBranch
	local -x GIT_CONFIG_VALUE_0=master

	epytest tests
}
