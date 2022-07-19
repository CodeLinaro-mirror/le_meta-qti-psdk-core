# Copyright (c) 2020, The Linux Foundation. All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are
# met:
#    * Redistributions of source code must retain the above copyright
#      notice, this list of conditions and the following disclaimer.
#    * Redistributions in binary form must reproduce the above
#      copyright notice, this list of conditions and the following
#      disclaimer in the documentation and/or other materials provided
#      with the distribution.
#    * Neither the name of The Linux Foundation nor the names of its
#      contributors may be used to endorse or promote products derived
#      from this software without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
# WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
# MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
# ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
# BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
# CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
# BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
# WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
# OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
# IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

# Changes from Qualcomm Innovation Center are provided under the following license:

# Copyright (c) 2022 Qualcomm Innovation Center, Inc. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause-Clear

## Script to do pre-configurations specific to current layer
## before calling oe-init-build-env


# Login function
login_function () {
    # user_username=$(whiptail --title "Username Box" --inputbox "Enter your username and choose Ok to continue." 10 60 3>&1 1>&2 2>&3)
    # if [ $? = 1 ];then
    #     echo "You chose Cancel."
    #     return
    # fi
    # user_password=$(whiptail --title "Password Box" --passwordbox "Enter your password and choose Ok to continue." 10 60 3>&1 1>&2 2>&3)
    # if [ $? = 1 ];then
    #     echo "You chose Cancel."
    #     return
    # fi
    user_username="qridetest"
    user_password="Robotics1234567890-"
    for i in {1..20}
    do
        echo "Logining......"
        startTime=`date +%Y%m%d-%H:%M:%S`
        startTime_s=`date +%s`
        
        login_log=$(qpm-cli --login "$user_username" "$user_password")
        login_status=$(echo $login_log | grep -q "Product catalog refreshed successfully" && echo "TRUE" || echo "FALSE")

        endTime=`date +%Y%m%d-%H:%M:%S`
        endTime_s=`date +%s`

        sumTime=$[ $endTime_s - $startTime_s ]

        echo "$startTime ---> $endTime" "Total:$sumTime seconds"

        if [ "$login_status" == "TRUE" ];then
            echo "QPM login is successful"
            echo ""
            break
        fi
        if [ $i -gt 3 ];then
            echo "[ERROR] QPM login fail"
            echo $login_log
            echo ""
            return 1
        fi
    done
}

if [ "$QRSDK" == "True" ];then
    echo "QRSDK = \"True\"" >> ${BUILDDIR}/conf/auto.conf
    # # Login status check
    # check_login_log=$(qpm-cli --check-login)
    # check_status=$(echo $check_login_log | grep -q "QPM is not logged in" && echo "FALSE" || echo "TRUE")
    # if [ "$check_status" == "TRUE" ];then
    #     txt_info=$(echo $check_login_log | sed -e 's/\[Info\] : //g')
    #     if (whiptail --title "Login Check Box" --yesno "$txt_info, do you need to change the current account?" 10 60); then
    #         login_function
    #     fi
    # else
    #     login_function
    # fi

    # temp here
    login_function

    # Get the SDK list
    SDKRECIPES="meta-qti-ubuntu/recipes-sdk"
    # SDKLIST=$(cd ${WS}/poky && find ${SDKRECIPES} -print | grep "/recipes-sdk/.*\.bb" | grep -v "\.inc" | sed -e 's/\.bb//g' | awk -F'/recipes-sdk/' '{print $NF}' | LANG=C sort)
    SDKLIST="qride"

    # Auth the functions sdk license
    for ITEM in $SDKLIST;do
        echo "checking $ITEM's license..."
        auth_log=$(qpm-cli --license-activate $ITEM)
        auth_status=$(echo $auth_log | grep -q "License activation is successful" && echo "TRUE" || echo "FALSE")
        if [ "$auth_status" == "FALSE" ];then
            echo "[ERROR] Your account is fail to activate new license using <$ITEM>. Please check your license."
            echo ""
            return 1
        else
            echo "$ITEM's license activate successfully"
            echo ""
        fi
    done

    # Install the functions sdk
    for ITEM in $SDKLIST; do
        echo ""
        echo "installing $ITEM ..."
        if [ ! -d ${BUILDDIR}/function_sdk ];then
            mkdir -p ${BUILDDIR}/function_sdk
        fi
        echo y | qpm-cli --install $ITEM --path ${BUILDDIR}/function_sdk/
        echo ""
        if [ $? = 1 ];then
            echo "[ERROR]  Fail to install <$ITEM>"
            return 1
        fi
    done
fi
