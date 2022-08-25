#
# QRSDK
#

PATH_prepend = "/usr/bin:"

# ###################################################
# Below code will be used to cp function-sdk to image
# ###################################################
do_fetch () {
        install -d ${S}
        cp -r ${FILESPATH}*.zip ${S}/
}

# ##################################################
# Below code will be enabled when AIC and SNPE ready
# ##################################################
# do_fetch () {
#     if [ ! -d "${FILESPATH}" ];then
#         bbfatal '${FILESPATH} is not exist, please install ${PN} first from QPM.'
#     elif [ "$(ls -A ${FILESPATH})" ];then
#         install -d ${S}
#         cp -r ${FILESPATH}/* ${S}/
#     else
#         bbfatal '${FILESPATH} is empty, please install ${PN} first from QPM.'
#     fi
# }

python do_unpack () {
    import os
    from pathlib import Path
    import shutil
    import subprocess

    def extract_sdk(dir):
        if not os.path.exists(dir):
            bb.fatal('{} not exist'.format(dir))
            return
        for entry in os.listdir(dir):
            path = os.path.join(dir, entry)
            if os.path.isdir(path):
                extract_sdk(path)
            else:
                extract_package(path)

    def extract_package(file):
        extract_funcs = [
            ('.tar.gz', extract_with_shutil),
            ('.tgz', extract_with_shutil),
            ('.tar.xz', extract_with_shutil),
            ('.txz', extract_with_shutil),
            ('.zip', extract_with_shutil),
            ('.tar', extract_with_shutil),
            ('.deb', extract_deb),
            ('.7z', extract_7z),
        ]
        for func in extract_funcs:
            if (file.endswith(func[0])):
                extract_file(file, func)

    def extract_file(file, func):
        out_path = file[:-len(func[0])]
        bb.note('extract {} to {}'.format(file, out_path))
        if not Path(out_path).exists():
            Path(out_path).mkdir()
        func[1](file, out_path)
        extract_sdk(out_path)

    def extract_with_shutil(file, out_path):
        shutil.unpack_archive(file, out_path)

    def extract_deb(file, out_path):
        # dpkg -X file out_path
        dpkg_cmd = "dpkg -X %s %s" %(file,out_path)
        subprocess.call(dpkg_cmd,shell=True)
        dpkg_cmd = "dpkg -e %s %s" %(file,out_path)
        subprocess.call(dpkg_cmd,shell=True)
        pass

    def extract_7z(file, out_path):
        # TODO
        # 7z x file -r -o out_path
        pass

    extract_sdk(d.getVar('S'))
}

python do_install() {
    import os
    import shutil

    def locate_extract_dir(dir):
        if(len(os.listdir(dir)) == 1 ):
            bb.note(dir + "/" + os.listdir(dir)[0])
            d.setVar("COPYDIR", dir + "/" + os.listdir(dir)[0])
            d.setVar("DIRNAME", os.listdir(dir)[0])
        else:
            for entry in os.listdir(dir):
                path = os.path.join(dir, entry)
                if os.path.isdir(path):
                    locate_extract_dir(path)

    locate_extract_dir(d.getVar('S'))
    shutil.copytree(d.getVar("COPYDIR"),d.getVar("D") + "/" + d.getVar("DIRNAME"))
}

SYSROOT_DIRS = "/${DIRNAME}/"
SYSROOT_DIRS_BLACKLIST = ""

do_fetch[cleandirs] = "${S}"
do_unpack[cleandirs] = ""
do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_prepare_recipe_sysroot[noexec] = "1"
do_populate_lic[noexec] = "1"
do_package_qa[noexec] = "1"

