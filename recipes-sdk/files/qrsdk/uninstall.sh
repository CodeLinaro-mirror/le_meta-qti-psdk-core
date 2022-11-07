#!/bin/sh

# Copyright (c) 2022 Qualcomm Innovation Center, Inc. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause-Clear

curPath=`pwd -P`
destDir=$curPath

function initialize()
{
    #Check root privilege
    if [ "$(id -u)" != "0" ]; then
        echo "This script must be run as root" 1>&2
        exit -1
    fi
}

function pre_remove()
{
    #run preremove of subdirs in qrsdk/scripts
    for file in `ls $curPath/scripts/`
    do
        if [ ! -d $file ];then
            $destDir/scripts/$file/prerm
            if [ $? -ne '0' ];then
                echo "$file pre-remove failed!"
                exit -1
            fi
        fi
    done
}

function remove()
{
    #remove sysroot
    # install packages
    opkg remove `find . -name "*.ipk" \
        | grep -v "\-dbg_" \
        | grep -v "\-dev_" \
        | grep -v "\-staticdev_" \
        | tr '\n' ' '` \
    || (echo "uninstall packages failed! Please retry!" && return -1)
}

function post_remove()
{
    #run postremove of subdirs in qrsdk/scripts
    for file in `ls $curPath/scripts/`
    do
        if [ ! -d $file ];then
            $destDir/scripts/$file/postrm
            if [ $? -ne '0' ];then
                echo "$file post-remove failed: $ret"
                exit -1
            fi
        fi
    done
}

function main()
{
    initialize
    pre_remove
    remove
    post_remove
}

main