vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO AlchemyViewer/collada-dom
    REF 4a8a0240cf25cde217192a519b315955264dbc54
    SHA512 a663cffe41dc9f0b3f1a0082e4d8891c145a1fe8dfad0de390d72d831c49ffb5846f0b37812486f6f8e6524ee920ae4af06a77bc2516e0f2031de038446fa193
    HEAD_REF v2.5.3
    PATCHES
        use-vcpkg-minizip.patch
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
      -DCMAKE_CXX_STANDARD=17
)

vcpkg_cmake_install()

vcpkg_cmake_config_fixup(CONFIG_PATH lib/cmake/collada-dom-2.5)

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")

# Handle copyright
file(INSTALL "${SOURCE_PATH}/licenses/license_e.txt" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}" RENAME copyright)

vcpkg_fixup_pkgconfig()
