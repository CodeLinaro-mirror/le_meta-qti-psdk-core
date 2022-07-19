#!/bin/bash

curPath="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd -P)"
echo "Install: QRSDK path: $curPath"
destDir=$curPath

trap 'on_cancel' INT

function on_cancel()
{
    echo -e "\n User cancelled! Please wait to clean..."
    $curPath/uninstall.sh
    exit 0
}

function initialize()
{
    #Check root privilege
    if [ "$(id -u)" != "0" ]; then
        echo "This script must be run as root" 1>&2
        exit -1
    fi
}

function pre_install()
{
    #run pre_install of subdirs in qrsdk/scripts
    for file in `ls $curPath/scripts/`
    do
        if [ ! -d $file ];then
            $destDir/scripts/$file/preinst
            if [ $? -ne '0' ];then
                echo "$file pre-install failed: $ret"
                return -1
            fi
        fi
    done
}

function install()
{
    #install libriries, headers, binaries etc. to target sysroot
    cp -rf $curPath/sysroot/. / || (echo "Copy files failed! Please retry!" && return -1)
}

function post_install()
{
    #run post_install of subdirs in qrsdk/scripts
    for file in `ls $curPath/scripts/`
    do
        if [ ! -d $file ];then
            $destDir/scripts/$file/postinst
            if [ $? -ne '0' ];then
                echo "$file post-install failed: $ret"
                return -1
            fi
        fi
    done
}

function error_exit()
{
    $curPath/uninstall.sh
    exit -1
}

function main()
{
    initialize
    pre_install || error_exit
    install || error_exit
    post_install || error_exit
}

main