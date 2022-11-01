inherit qrsdk_base

LICENSE = "Qualcomm-Technologies-Inc.-Proprietary"

# the information of function sdk package(s)
SDKSPATH = "${TOPDIR}/function_sdk/snapdragon_npe_sdk.la.1.0_installer_16000.1.zip"

FILES_SKIP = "${D}/snpe-1.60.0.3313/lib/x86_64-linux-clang \
              ${D}/snpe-1.60.0.3313/lib/aarch64-android-clang6.0 \
              ${D}/snpe-1.60.0.3313/lib/aarch64-oe-linux-gcc8.2 \
              ${D}/snpe-1.60.0.3313/lib/aarch64-ubuntu-gcc7.5 \
              ${D}/snpe-1.60.0.3313/lib/arm-android-clang6.0 \
              ${D}/snpe-1.60.0.3313/lib/arm-oe-linux-gcc8.2hf \
              ${D}/snpe-1.60.0.3313/bin/aarch64-android-clang6.0 \
              ${D}/snpe-1.60.0.3313/bin/aarch64-oe-linux-gcc8.2 \
              ${D}/snpe-1.60.0.3313/bin/aarch64-ubuntu-gcc7.5 \
              ${D}/snpe-1.60.0.3313/bin/arm-android-clang6.0 \
              ${D}/snpe-1.60.0.3313/bin/arm-oe-linux-gcc8.2hf \
              ${D}/snpe-1.60.0.3313/bin/x86_64-linux-clang \
              ${D}/snpe-1.60.0.3313/lib/python/qti/tvm/libtvm.so \
              "