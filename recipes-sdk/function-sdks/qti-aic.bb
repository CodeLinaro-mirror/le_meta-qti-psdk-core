inherit qrsdk_base

LICENSE = "Qualcomm-Technologies-Inc.-Proprietary"

# the information of function sdk package(s)
SDKSPATH = "${TOPDIR}/function_sdk/aic_platform_sdk.zip.1.0_installer_arm_ubuntu_00060.106-28-22_07_29_47.zip"

FILES_SKIP = "${D}/qaic-platform-sdk-1.6.121/common/sectools/bin/LIN/ecies \
              ${D}/qaic-platform-sdk-1.6.121/aarch64/test_suite/powerstress/Workload/* \
              "
