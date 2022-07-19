# multi_video_session
#Push scripts

adb push ./start_weston.sh /data

adb push ./multi_video_session.py /data



#terminal A to start weston
adb shell
bash start_weston.sh

#terminal B to run multi_video_session
adb shell

#h265
python3 /data/multi_video_session.py --codec h265 --session_num 24 /data/test_video_265_clock.mp4

#h264
python3 /data/multi_video_session.py --codec h264 --session_num 24 /data/test_video_264_baseline.mp4
