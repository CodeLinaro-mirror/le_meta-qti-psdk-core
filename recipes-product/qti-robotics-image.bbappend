CORE_IMAGE_EXTRA_INSTALL += "packagegroup-qti-qrsdk"

ARTIFACTS = "${DEPLOY_DIR}/artifacts"
SDK_PN = "product_sdk"
SDKDIR = "${TOPDIR}/${SDK_PN}"
deploy_product_sdk () {
    cp ${DEPLOY_DIR}/${IMAGE_PKGTYPE}/aarch64/packagegroup-qti-qrsdk*.${IMAGE_PKGTYPE} ${SDKDIR}/
    if [ ! -d "${ARTIFACTS}" ];then
        mkdir ${ARTIFACTS}
    else
        rm -rf ${ARTIFACTS}/*
    fi
    cd ${SDKDIR}
    tar -zcf ${ARTIFACTS}/${SDK_PN}.tar.gz ./*
    cd -
}

ROOTFS_POSTUNINSTALL_COMMAND += " deploy_product_sdk"
