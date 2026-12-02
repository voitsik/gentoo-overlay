# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYPI_VERIFY_REPO=https://github.com/h5netcdf/h5netcdf
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="Pythonic interface to netCDF4 via h5py"
HOMEPAGE="
	https://h5netcdf.org/
	https://github.com/h5netcdf/h5netcdf
	https://pypi.org/project/h5netcdf/
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/h5py[${PYTHON_USEDEP}]
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/packaging[${PYTHON_USEDEP}]
"
BDEPEND="
	>=dev-python/setuptools-scm-7.0[${PYTHON_USEDEP}]
	dev-python/wheel[${PYTHON_USEDEP}]
	test? ( dev-python/netcdf4[${PYTHON_USEDEP}] )
"

EPYTEST_DESELECT=(
	# Reads a remote HDF5 file from S3.
	h5netcdf/tests/test_h5netcdf.py::test_ros3
)
EPYTEST_PLUGINS=()
distutils_enable_tests pytest
