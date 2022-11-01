inherit qrsdk_base_ipk

LICENSE = "Qualcomm-Technologies-Inc.-Proprietary"

# the information of function sdk package(s)
FILESPATH =+ "${TOPDIR}/function_sdk/:"

SRC_URI = "file://opkg.conf"
SRC_URI =+ "file://ros2_foxy_sdk.tar.gz"
