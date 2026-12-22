# CommonLibSSE-NG (alandtse's maintained fork): supports Skyrim 1.5.97 to 1.7.104, including the Address Library
# format introduced with 1.7.99. The older CharmedBaryon port (3.7.0) can't load on 1.7.x.
vcpkg_check_linkage(ONLY_STATIC_LIBRARY)

vcpkg_from_git(
    OUT_SOURCE_PATH SOURCE_PATH
    URL https://github.com/alandtse/CommonLibVR
    REF 3dd2ae7aca879cda9e74963f658e95024fd65506 # v22.2.0
)

# The checkout leaves out the openvr submodule; these are the only two files the build uses from it.
set(OPENVR_REF 60eb187801956ad277f1cae6680e3a410ee0873b)
vcpkg_download_distfile(OPENVR_HEADER
    URLS "https://raw.githubusercontent.com/ValveSoftware/openvr/${OPENVR_REF}/headers/openvr.h"
    FILENAME "openvr-${OPENVR_REF}.h"
    SHA512 d7a7644a7f532b920f59d831a982d0fce5868ef78a9f45a5c3f2a39000c48d1fafa7d8918b2bf8b44082dcc442e49bad15a8815687c255bb1e1252690d54b2b2
)
vcpkg_download_distfile(OPENVR_LIB
    URLS "https://raw.githubusercontent.com/ValveSoftware/openvr/${OPENVR_REF}/lib/win64/openvr_api.lib"
    FILENAME "openvr_api-${OPENVR_REF}.lib"
    SHA512 7c4e5eab580d30a2459f6748a877aa893794346e54bf08cb9b5147ef1dbc02dcbd61c60259c6af549efd42d647742d95f79cd84a1a2001e8c0fdabeb749d8e49
)
file(MAKE_DIRECTORY "${SOURCE_PATH}/extern/openvr/headers" "${SOURCE_PATH}/extern/openvr/lib/win64")
file(COPY_FILE "${OPENVR_HEADER}" "${SOURCE_PATH}/extern/openvr/headers/openvr.h")
file(COPY_FILE "${OPENVR_LIB}" "${SOURCE_PATH}/extern/openvr/lib/win64/openvr_api.lib")

# Patch safety checks trampoline hooks (this plugin has none) and would download MinHook during the build.
vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DBUILD_TESTS=OFF
        -DCOMMONLIB_ENABLE_IPO=OFF
        -DSKSE_SUPPORT_PATCH_SAFETY=OFF
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(PACKAGE_NAME CommonLibSSE CONFIG_PATH lib/cmake/CommonLibSSE)
vcpkg_copy_pdbs()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/COPYING.txt" "${SOURCE_PATH}/EXCEPTIONS.md" "${SOURCE_PATH}/licenses/LICENSE-MIT.txt")
