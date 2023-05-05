PACKAGES = "${PN}"
FILES:${PN} = "/${SDK_PN}/"
DEPENDS:remove += "${BASEDEPENDS}"

# We only need the packaging tasks - disable the rest
do_patch[noexec] = "1"
do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_populate_sysroot[noexec] = "1"
do_populate_lic[noexec] = "1"
do_package_qa[noexec] = "1"
INSANE_SKIP:${PN} += "already-stripped"
ALLOW_EMPTY:${PN} = "1"