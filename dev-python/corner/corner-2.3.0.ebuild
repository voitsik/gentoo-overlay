# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Make some beautiful corner plots"
HOMEPAGE="
	https://pypi.org/project/corner/
	https://github.com/dfm/corner.py
"

LICENSE="BSD-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/arviz[${PYTHON_USEDEP}]
	>=dev-python/matplotlib-2.1[${PYTHON_USEDEP}]
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/scipy[${PYTHON_USEDEP}]
"
BDEPEND="
	dev-python/hatch-vcs[${PYTHON_USEDEP}]
	test? ( ${RDEPEND} )
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	# PNG baselines are sensitive to the system FreeType version.
	epytest -k 'not png' tests
}
