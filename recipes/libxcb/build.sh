PKG_CODE="SSTxcb"
VERSION="1.17.0"
URL="https://xorg.freedesktop.org/archive/individual/lib/libxcb-1.17.0.tar.xz"
SHA256="599ebf9996710fea71622e6e184f3a8ad5b43d0e5fa8c4e407123c88a59a6d55"

build_libxcb() {
    banner "Building: libxcb ${VERSION}"
    local staging_destination="${STAGING}/libxcb"
    rm -rf "$staging_destination" "${WORK}/libxcb-${VERSION}"

    ensure_deps libxcb

    download "${URL}" "${SOURCES}/libxcb-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/libxcb-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libxcb-${VERSION}.tar.xz"

    # xproto.pc and other protocol pkg-config files are provided by
    # libx11compat (installed during sysroot prep in common.sh).

    # libxcb needs xcb-proto's Python modules and XML.
    export PYTHONPATH="${SYSROOT}${PREFIX}/lib/python3.13/site-packages:${PYTHONPATH:-}"

    # Make sure libxau's xau.pc (staged by ensure_deps above) is visible to
    # pkg-config. common.sh exports a global PKG_CONFIG_PATH, but re-assert
    # here so a caller that scrubs the environment still finds xau.pc,
    # xdmcp.pc, and the xcb-proto .pc files in the sysroot.
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"
    export PKG_CONFIG_LIBDIR="${SYSROOT}${PREFIX}/lib/pkgconfig:${SYSROOT}${PREFIX}/share/pkgconfig:${SYSROOT}/usr/lib/pkgconfig"
    export PKG_CONFIG_PATH="${PKG_CONFIG_LIBDIR}"
    std_cross_build libxcb "${WORK}/libxcb-${VERSION}" "$staging_destination" \
        --disable-static \
        --enable-xinput \
        --enable-xkb \
        XORG_MACROS_CFLAGS=" " \
        XORG_MACROS_LIBS=" "

    unset PYTHONPATH

    # Stage for downstream (Qt and xcb-util need libxcb)
    cp -rP "${staging_destination}${PREFIX}/lib"/libxcb*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/xcb*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/libxcb"
}
