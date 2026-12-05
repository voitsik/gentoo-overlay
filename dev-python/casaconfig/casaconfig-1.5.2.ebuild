# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="CASA Operational Configuration Package"
HOMEPAGE="
	https://pypi.org/project/casaconfig/
	https://github.com/casangi/casaconfig
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/certifi-2023.5.7[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		${RDEPEND}
	)
"

src_prepare() {
	mv tests casaconfig/ || die
	distutils-r1_src_prepare
}

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	local suite=casaconfig/tests/test_casaconfig.py::casaconfig_test

	mkdir -p "${HOME}/.casa" || die

	# The other tests require network access or casatools.
	epytest \
		"${suite}::test_file_exists" \
		"${suite}::test_config_import" \
		"${suite}::test_exceptions_no_data"
}
