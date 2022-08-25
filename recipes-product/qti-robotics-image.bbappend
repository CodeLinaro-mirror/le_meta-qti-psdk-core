CORE_IMAGE_EXTRA_INSTALL += "${@bb.utils.contains('QRSDK', 'True', 'packagegroup-qti-qrsdk', '', d)}"

SDKDIR = "${TOPDIR}/sdk_output"
deploy_product_sdk () {
    if [ [! -s "${SDKDIR}/product_sdk.tar.gz"] || [! -s "${DEPLOY_DIR_IMAGE}/product_sdk.tar.gz"] ];then
        bbfatal "Product SDK can not deploy. Please don't move, after packagegroup-qti-qrsdk recipe finish."
    fi
    mv ${SDKDIR}/product_sdk.tar.gz ${DEPLOY_DIR_IMAGE}/
    rm -rf ${SDKDIR}
}
ROOTFS_POSTUNINSTALL_COMMAND += " ${@bb.utils.contains('QRSDK', 'True', 'deploy_product_sdk', '', d)}"