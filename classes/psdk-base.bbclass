SDKPATH = "${TOPDIR}/function_sdk/"
PACKAGES = "${PN}"
FILES:${PN} = "/${SDK_PN}/"

# python () {
#     sdk_name = ['qim_sdk', 'qirf_sdk', 'snpe_sdk']
#     for var in sdk_name:
#         if os.path.exists(os.path.join(d.getVar('SDKPATH'), var)):
#             bb.note("Setting %s ..." %var)
#             d.appendVar('DISTRO_FEATURES', " " + var)
# }

# We only need the packaging tasks - disable the rest
do_patch[noexec] = "1"
do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_populate_sysroot[noexec] = "1"
do_populate_lic[noexec] = "1"
do_package_qa[noexec] = "1"
INSANE_SKIP:${PN} += "already-stripped"
ALLOW_EMPTY:${PN} = "1"