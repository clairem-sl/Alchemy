vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO AlchemyViewer/viewer-branding
    REF "v${VERSION}"
    SHA512 c31e363661800a0d4f4466d24f2e5ae8bd86170b34c5ddc19c68b6abcbb0950a3c85bc274928a402dbefef105910a3f4ff6cf27dcb85e82c7a877064eead5a09
    HEAD_REF main
)

file(INSTALL "${SOURCE_PATH}/assets/installer" "${SOURCE_PATH}/assets/viewer" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")
file(INSTALL "${SOURCE_PATH}/LICENSE" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}" RENAME copyright)
