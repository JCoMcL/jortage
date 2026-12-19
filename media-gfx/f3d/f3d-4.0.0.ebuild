# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# TODO: these plugins/modules are not packaged in ::gentoo yet:
# - draco (dev-libs/draco >= 1.5.6)
# - usd (pxr/OpenUSD)
# - webifc (web-ifc)
# - ANARI, OpenXR, OSPRay raytracing (VTK modules are disabled in ::gentoo)

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )

inherit cmake python-single-r1 xdg-utils

DESCRIPTION="Fast and minimalist 3D viewer"
HOMEPAGE="https://f3d.app/ https://github.com/f3d-app/f3d"

SRC_URI="https://github.com/f3d-app/f3d/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

# BSD: F3D itself, dmon, clip; MIT: cxxopts, nlohmann_json, ImGui;
# OFL-1.1: bundled font; ZLIB: tinyfiledialogs.
LICENSE="BSD BSD-2 MIT OFL-1.1 ZLIB"
SLOT="0"
KEYWORDS="~amd64"

IUSE="
	alembic assimp ffmpeg +hdf java occt openexr pdal python vdb webp
"

REQUIRED_USE="python? ( ${PYTHON_REQUIRED_USE} )"

# GitHub source archives only contain Git LFS pointers for the test data.
RESTRICT="test"

RDEPEND="
	>=sci-libs/vtk-9.5:=[rendering]
	virtual/opengl
	alembic? ( >=media-gfx/alembic-1.8.5:= )
	assimp? ( >=media-libs/assimp-5.4:= )
	hdf? ( sci-libs/vtk:=[netcdf] )
	java? ( >=virtual/jre-17:= )
	occt? ( sci-libs/opencascade:= )
	openexr? ( >=media-libs/openexr-3.0.1:= )
	pdal? ( sci-libs/pdal:= sci-libs/vtk[pdal] )
	python? ( ${PYTHON_DEPS} >=dev-python/pybind11-3.0.0 )
	vdb? (
		media-gfx/openvdb:=
		sci-libs/vtk[openvdb]
	)
	webp? ( media-libs/libwebp:= )
	ffmpeg? ( media-video/ffmpeg:= )
"
DEPEND="${RDEPEND}
	java? ( >=virtual/jdk-17:= )
	media-libs/libpng:=
	x11-libs/libX11
"
BDEPEND="virtual/pkgconfig"

PATCHES=( "${FILESDIR}/${PN}-vtk-testingcore.patch" )

pkg_setup() {
	use python && python-single-r1_pkg_setup
}

src_prepare() {
	cmake_src_prepare

	# media-libs/libwebp is autotools-based in Gentoo and provides no
	# CMake package config, so supply the find module F3D looks for.
	if use webp; then
		cp "${FILESDIR}/FindWebP.cmake" "${S}/cmake/" || die
	fi
}

src_configure() {
	local mycmakeargs=(
		# No Git LFS data in release tarballs.
		-DBUILD_TESTING=OFF

		# No additional dependencies, useful for the libf3d C API.
		-DF3D_BINDINGS_C=ON
		-DF3D_BINDINGS_JAVA=$(usex java)
		-DF3D_BINDINGS_PYTHON=$(usex python)

		-DF3D_MODULE_EXR=$(usex openexr)
		-DF3D_MODULE_FFMPEG=$(usex ffmpeg)
		-DF3D_MODULE_WEBP=$(usex webp)

		-DF3D_PLUGIN_BUILD_ALEMBIC=$(usex alembic)
		-DF3D_PLUGIN_BUILD_ASSIMP=$(usex assimp)
		-DF3D_PLUGIN_BUILD_HDF=$(usex hdf)
		-DF3D_PLUGIN_BUILD_OCCT=$(usex occt)
		-DF3D_PLUGIN_BUILD_PDAL=$(usex pdal)
		-DF3D_PLUGIN_BUILD_VDB=$(usex vdb)
	)

	if use python; then
		mycmakeargs+=( -DPython_EXECUTABLE="${PYTHON}" )
	fi

	cmake_src_configure
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_mimeinfo_database_update
	xdg_desktop_database_update
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_mimeinfo_database_update
	xdg_desktop_database_update
}
