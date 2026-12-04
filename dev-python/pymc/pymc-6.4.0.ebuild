# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 optfeature

DESCRIPTION="Bayesian Modeling and Probabilistic Programming in Python"
HOMEPAGE="
	https://www.pymc.io/
	https://github.com/pymc-devs/pymc
	https://pypi.org/project/pymc/
"
# The PyPI sdist omits most tests and their fixtures.
SRC_URI="
	https://github.com/pymc-devs/pymc/archive/v${PV}.tar.gz
		-> ${P}.gh.tar.gz
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

# The default sampler progress bar imports matplotlib.colors.
RDEPEND="
	>=dev-python/arviz-1.1.0[${PYTHON_USEDEP}]
	<dev-python/arviz-2.0[${PYTHON_USEDEP}]
	>=dev-python/better-optimize-0.5.1[${PYTHON_USEDEP}]
	<dev-python/better-optimize-0.6[${PYTHON_USEDEP}]
	>=dev-python/cachetools-4.2.1[${PYTHON_USEDEP}]
	<dev-python/cachetools-8[${PYTHON_USEDEP}]
	dev-python/cloudpickle[${PYTHON_USEDEP}]
	dev-python/matplotlib[${PYTHON_USEDEP}]
	>=dev-python/numpy-1.25.0[${PYTHON_USEDEP}]
	>=dev-python/pandas-0.24.0[${PYTHON_USEDEP}]
	>=dev-python/pytensor-3.3.6[${PYTHON_USEDEP}]
	<dev-python/pytensor-3.4[${PYTHON_USEDEP}]
	>=dev-python/rich-13.7.1[${PYTHON_USEDEP}]
	>=dev-python/scipy-1.4.1[${PYTHON_USEDEP}]
	>=dev-python/threadpoolctl-3.1.0[${PYTHON_USEDEP}]
	<dev-python/threadpoolctl-4[${PYTHON_USEDEP}]
	>=dev-python/typing-extensions-3.7.4[${PYTHON_USEDEP}]
"
BDEPEND="
	~dev-python/versioneer-0.29[${PYTHON_USEDEP}]
	test? (
		${RDEPEND}
		dev-python/graphviz[${PYTHON_USEDEP}]
		dev-python/netcdf4[${PYTHON_USEDEP}]
		dev-python/networkx[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_test() {
	local -x PYTENSOR_FLAGS="floatX=float64,base_compiledir=${BUILD_DIR}/pytensor"

	# Follow the test-subset matrix of the upstream Ubuntu job.
	epytest \
		tests/test_util.py \
		tests/test_pytensorf.py \
		tests/test_math.py \
		tests/test_root_namespace.py \
		tests/backends/test_base.py \
		tests/backends/test_ndarray.py \
		tests/step_methods/hmc/test_hmc.py \
		tests/test_func_utils.py \
		tests/distributions/test_shape_utils.py \
		tests/distributions/test_mixture.py \
		tests/test_testing.py \
		tests/progress_bar/test_manager.py \
		tests/progress_bar/test_marimo.py
	epytest \
		tests/distributions/test_continuous.py \
		tests/distributions/test_multivariate.py \
		tests/distributions/moments/test_means.py
	epytest \
		tests/distributions/test_censored.py \
		tests/distributions/test_custom.py \
		tests/distributions/test_simulator.py \
		tests/sampling/test_deterministic.py \
		tests/sampling/test_forward.py \
		tests/sampling/test_population.py \
		tests/stats/test_convergence.py \
		tests/stats/test_log_density.py \
		tests/distributions/test_distribution.py \
		tests/distributions/test_discrete.py
	epytest \
		tests/tuning/test_scaling.py \
		tests/tuning/test_starting.py \
		tests/tuning/test_scipy_interface.py \
		tests/distributions/test_dist_math.py \
		tests/distributions/test_transform.py \
		tests/sampling/test_mcmc.py \
		tests/sampling/test_parallel.py \
		tests/test_printing.py
	epytest \
		tests/distributions/test_timeseries.py \
		tests/gp/test_cov.py \
		tests/gp/test_hsgp_approx.py \
		tests/gp/test_gp.py \
		tests/gp/test_mean.py \
		tests/gp/test_util.py \
		tests/model/test_core.py \
		tests/model/test_fgraph.py \
		tests/model/transform/test_basic.py \
		tests/model/transform/test_conditioning.py \
		tests/model/transform/test_deterministic.py \
		tests/model/transform/test_optimization.py \
		tests/model/test_transform_values.py \
		tests/test_model_graph.py \
		tests/ode/test_ode.py \
		tests/ode/test_utils.py \
		tests/step_methods/hmc/test_quadpotential.py \
		tests/step_methods/test_state.py
	# Omit test_mcbackend.py, test_zarr.py and test_transform_value.py:
	# their dependencies (mcbackend, zarr<3 and numdifftools) are unavailable.
	epytest \
		tests/distributions/test_truncated.py \
		tests/logprob/test_abstract.py \
		tests/logprob/test_arithmetic.py \
		tests/logprob/test_basic.py \
		tests/logprob/test_binary.py \
		tests/logprob/test_checks.py \
		tests/logprob/test_censoring.py \
		tests/logprob/test_composite_logprob.py \
		tests/logprob/test_cumsum.py \
		tests/logprob/test_linalg.py \
		tests/logprob/test_mixture.py \
		tests/logprob/test_order.py \
		tests/logprob/test_rewriting.py \
		tests/logprob/test_scan.py \
		tests/logprob/test_tensor.py \
		tests/logprob/test_switch.py \
		tests/logprob/test_transforms.py \
		tests/logprob/test_utils.py
	epytest \
		tests/dims/distributions/test_core.py \
		tests/dims/distributions/test_censored.py \
		tests/dims/distributions/test_scalar.py \
		tests/dims/distributions/test_vector.py \
		tests/dims/test_model.py
}

pkg_postinst() {
	optfeature "producing a graphviz Digraph from a PyMC model" dev-python/graphviz
	optfeature "producing a networkx Digraph from a PyMC model" dev-python/networkx
}
