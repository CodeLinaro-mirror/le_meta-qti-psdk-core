# Packagegroup-qti-sdk configuration
LICENSE = "Qualcomm-Technologies-Inc.-Proprietary"

FILESPATH =+ "${WORKSPACE}/vendor/qcom/opensource/qrsdk_oss/qrsdk_config/:"

SRC_URI = "file://config.json"
SRC_URI =+ "file://qrsdk"

DEPENDS = "qti-snpe \
           qti-aic \
           gstreamer1.0-plugins-qtivdec \
           gstreamer1.0-plugins-qti-oss-vtransform \
           gstreamer1.0-plugins-qti-oss-mlvconverter \
           gstreamer1.0-plugins-qti-oss-mlvdetection \
           gstreamer1.0-plugins-qti-oss-batch \
           gstreamer1.0-plugins-qti-oss-mldemux \
           gstreamer1.0-plugins-qti-oss-base \
           gstreamer1.0-plugins-qti-oss-mlmeta \
           gstreamer1.0-plugins-qti-oss-vcomposer \
           ${@bb.utils.contains("MACHINE_FEATURES", "qti-aic", "gstreamer1.0-plugins-qti-oss-mlaic", "", d)} \
           "

PACKAGES = "${PN}"

FILES_${PN} = "/"

python do_install () {
    import os
    import json
    from pathlib import Path
    import glob
    import subprocess

    def translate_path(sysroot_path, old_path):
        package_name = old_path[:old_path.find("/")]
        new_path = sysroot_path + "/" + old_path
        if "gstreamer1.0" in package_name:
            if os.path.exists((componentdir + "/aarch64/" + package_name)):
                new_path = componentdir + "/aarch64/" + old_path
            elif os.path.exists((componentdir + "/%s/" + package_name) %machine_arch):
                new_path = componentdir + ("/%s/" %machine_arch) + old_path
            else:
                bb.warn("%s can not find, please check the location." %package_name)
        return new_path

    def pickup_files(config_path, function_sdk_path, product_sdk_path):
        path = Path(config_path)
        bb.note("config file: %s" %path)
        if not path.exists():
            bb.fatal("config file: %s not exist" %path)
            return
        config = json.load(path.open(mode='r'))
        bb.note("function sdk info is below: %s" %config['function_sdks'])

        for sdk in config['function_sdks']:
            bb.note("function sdk name is below: %s" %sdk['name'])
            bb.note("function sdk pickup_files is below: %s" %sdk['pickup_files'])
            for pick in sdk['pickup_files']:
                for src in pick['from']:
                    to_path = product_sdk_path + "/" + pick['to']
                    from_path = translate_path(function_sdk_path, src)
                    bb.note("to_path: %s" %to_path)
                    bb.note("from_path: %s" %from_path)
                    for f in glob.glob(from_path):
                        bb.note("f = %s" %f)
                        if not os.path.exists(f):
                            bb.fatal("%s is not exsit, please check your config file" %f)
                        if not (os.path.exists(to_path[:to_path.rfind("/")])):
                            bb.note("%s is not exsit, have create it firstly" %to_path[:to_path.rfind("/")])
                            os.makedirs(to_path[:to_path.rfind("/")])
                        bb.note("pick from <%s> to <%s>" %(f,to_path))
                        copy_cmd = "cp -r %s %s" %(f,to_path)
                        subprocess.call(copy_cmd,shell=True)

    machine_arch = d.getVar('MACHINE_ARCH')
    sysrootdir = d.getVar('RECIPE_SYSROOT')
    componentdir = d.getVar('COMPONENTS_DIR')
    imagedir = d.getVar('D')
    qrsdkdir = d.getVar('WORKDIR') + "/qrsdk"
    configfile = d.getVar('WORKDIR') + "/config.json"
    pickup_files(configfile, sysrootdir, imagedir)

    # copy qrsdk files, likes example and (un)install.sh
    copy_cmd = "cp -r %s/* %s/" %(qrsdkdir,imagedir)
    subprocess.call(copy_cmd,shell=True)

}

SSTATETASKS += "do_generate_product_sdk "
COPY_KERNEL_BUILD_DIR = "${WORKDIR}/sdk_output"
SDK_DIR = "${TOPDIR}/sdk_output"

do_generate_product_sdk[sstate-inputdirs] = "${COPY_KERNEL_BUILD_DIR}"
do_generate_product_sdk[sstate-outputdirs] = "${SDK_DIR}"
do_generate_product_sdk[dirs] = "${COPY_KERNEL_BUILD_DIR} ${SDK_DIR}"
do_generate_product_sdk[cleandirs] = "${COPY_KERNEL_BUILD_DIR} ${SDK_DIR}"
do_generate_product_sdk[stamp-extra-info] = "${MACHINE_ARCH}"

# Add a task to generate product sdk
fakeroot do_generate_product_sdk () {
    # cp -r ${WORKDIR}/qrsdk/* ${D}/
    if [ -s "${COPY_KERNEL_BUILD_DIR}/product_sdk.tar.gz" ];then
        rm -rf ${COPY_KERNEL_BUILD_DIR}/product_sdk.tar.gz
    fi
    cd ${D}
    tar -zcf ${COPY_KERNEL_BUILD_DIR}/product_sdk.tar.gz ./*
    cd -
}

python do_generate_product_sdk_setscene() {
    sstate_setscene(d)
}

addtask do_generate_product_sdk_setscene
addtask do_generate_product_sdk after do_package before do_packagedata

# add a task to remove multilib in image, will not impact tarbell
remove_multilib () {
    rm -rf ${D}/sysroot/usr/lib/libgstqtimlbase.so
    rm -rf ${D}/sysroot/usr/lib/libgstqtivideobase.so
}

# We only need the packaging tasks - disable the rest
do_patch[noexec] = "1"
do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_populate_sysroot[noexec] = "1"
do_populate_lic[noexec] = "1"
do_package_qa[noexec] = "1"
do_package[prefuncs] += " remove_multilib"



