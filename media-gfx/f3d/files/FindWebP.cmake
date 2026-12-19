# Gentoo builds media-libs/libwebp with autotools, so it does not install
# WebPConfig.cmake.  Provide the imported target F3D expects.

find_path(WEBP_INCLUDE_DIR NAMES webp/decode.h)
find_library(WEBP_LIBRARY NAMES webp)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(WebP
	REQUIRED_VARS WEBP_LIBRARY WEBP_INCLUDE_DIR
)

if(WebP_FOUND AND NOT TARGET WebP::webp)
	add_library(WebP::webp UNKNOWN IMPORTED)
	set_target_properties(WebP::webp PROPERTIES
		IMPORTED_LOCATION "${WEBP_LIBRARY}"
		INTERFACE_INCLUDE_DIRECTORIES "${WEBP_INCLUDE_DIR}"
	)
endif()

mark_as_advanced(WEBP_INCLUDE_DIR WEBP_LIBRARY)
