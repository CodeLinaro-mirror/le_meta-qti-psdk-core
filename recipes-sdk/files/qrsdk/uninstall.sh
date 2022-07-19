#!/bin/bash

curPath="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd -P)"
echo "Uninstall: QRSDK path: $curPath"
destDir=$curPath

function initialize()
{
    #Check root privilege
    if [ "$(id -u)" != "0" ]; then
        echo "This script must be run as root" 1>&2
        exit -1
    fi

    if ! command -v tree &> /dev/null; then
        apt install tree || exit -1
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
    for file in `tree -ifF $curPath/sysroot/`
    do
        if [ -f $file ];then
            file=`echo ${file:$(echo "$curPath/sysroot" | wc -L)}`
            rm $file -rf
            if [ $? -ne '0' ];then
                echo "$file pre-remove failed: $ret"
                exit -1
            fi
        fi
    done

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

    #remove extra dir
    rm /opt/qti-aic -rf
}

function main()
{
    initialize
    pre_remove
    remove
    post_remove
}

main