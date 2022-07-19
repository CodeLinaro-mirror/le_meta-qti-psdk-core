#!/bin/bash
mkdir -p /run/user/root
export XDG_RUNTIME_DIR=/run/user/root
echo -5 > /proc/self/autogroup
nice -n -5 weston --tty=1 --connector=29 --idle-time=0