# 24 1080p stream resnet101 + Overlay + Display composition

## Push test files





## Command:

Start weston in terminal 1:

```shell
adb shell "mkdir -p /usr/bin/weston_socket"
adb shell "chmod 777 /usr/bin/weston*"
adb shell "export XDG_RUNTIME_DIR=/usr/bin/weston_socket
adb shell "mkdir --parents $XDG_RUNTIME_DIR
adb shell "chmod 0700 $XDG_RUNTIME_DIR"
adb shell "(export XDG_RUNTIME_DIR=/usr/bin/weston_socket; weston --tty=1 --connector=29 --idle-time=0)"
```



Run gstreamer plugin in terminal 2:

```shell
export XDG_RUNTIME_DIR=/usr/bin/weston_socket && ulimit -n 4096 && gst-launch-1.0 -e --gst-debug=2,fpsdisplaysink:6 qtimlaic name=aic devices="<0>" activations=3 model=/data/RESNET101/8_batch_3_NSPs/programqpc.bin \
qtibatch name=batch_1 ! queue ! qtimlvconverter ! queue ! aic. aic. ! queue ! qtimldemux name=mldemux_1 \
qtibatch name=batch_2 ! queue ! qtimlvconverter ! queue ! aic. aic. ! queue ! qtimldemux name=mldemux_2 \
qtibatch name=batch_3 ! queue ! qtimlvconverter ! queue ! aic. aic. ! queue ! qtimldemux name=mldemux_3 \
qtivcomposer name=mixer \
sink_0::position="<0, 0>" sink_0::dimensions="<384, 216>" \
sink_1::position="<384,  0>" sink_1::dimensions="<384, 216>" \
sink_2::position="<768, 0>" sink_2::dimensions="<384, 216>" \
sink_3::position="<1152, 0>" sink_3::dimensions="<384, 216>" \
sink_4::position="<1536, 0>" sink_4::dimensions="<384, 216>" \
sink_5::position="<0, 216>" sink_5::dimensions="<384, 216>" \
sink_6::position="<384, 216>" sink_6::dimensions="<384, 216>" \
sink_7::position="<768, 216>" sink_7::dimensions="<384, 216>" \
sink_8::position="<1152,  216>" sink_8::dimensions="<384, 216>" \
sink_9::position="<1536,  216>" sink_9::dimensions="<384, 216>" \
sink_10::position="<0, 432>" sink_10::dimensions="<384, 216>" \
sink_11::position="<384, 432>" sink_11::dimensions="<384, 216>" \
sink_12::position="<1152, 432>" sink_12::dimensions="<384, 216>" \
sink_13::position="<1536, 432>" sink_13::dimensions="<384, 216>" \
sink_14::position="<0, 648>" sink_14::dimensions="<384, 216>" \
sink_15::position="<384, 648>" sink_15::dimensions="<384, 216>" \
sink_16::position="<768, 648>" sink_16::dimensions="<384, 216>" \
sink_17::position="<1152, 648>" sink_17::dimensions="<384, 216>" \
sink_18::position="<1536, 648>" sink_18::dimensions="<384, 216>" \
sink_19::position="<0, 864>" sink_19::dimensions="<384, 216>" \
sink_20::position="<384, 864>" sink_20::dimensions="<384, 216>" \
sink_21::position="<768, 864>" sink_21::dimensions="<384, 216>" \
sink_22::position="<1152, 864>" sink_22::dimensions="<384, 216>" \
sink_23::position="<1536, 864>" sink_23::dimensions="<384, 216>" \
sink_24::position="<0, 0>" sink_24::dimensions="<192, 108>" \
sink_25::position="<384,  0>" sink_25::dimensions="<192, 108>" \
sink_26::position="<768, 0>" sink_26::dimensions="<192, 108>" \
sink_27::position="<1152, 0>" sink_27::dimensions="<192, 108>" \
sink_28::position="<1536, 0>" sink_28::dimensions="<192, 108>" \
sink_29::position="<0, 216>" sink_29::dimensions="<192, 108>" \
sink_30::position="<384, 216>" sink_30::dimensions="<192, 108>" \
sink_31::position="<768, 216>" sink_31::dimensions="<192, 108>" \
sink_32::position="<1152,  216>" sink_32::dimensions="<192, 108>" \
sink_33::position="<1536,  216>" sink_33::dimensions="<192, 108>" \
sink_34::position="<0, 432>" sink_34::dimensions="<192, 108>" \
sink_35::position="<384, 432>" sink_35::dimensions="<192, 108>" \
sink_36::position="<1152, 432>" sink_36::dimensions="<192, 108>" \
sink_37::position="<1536, 432>" sink_37::dimensions="<192, 108>" \
sink_38::position="<0, 648>" sink_38::dimensions="<192, 108>" \
sink_39::position="<384, 648>" sink_39::dimensions="<192, 108>" \
sink_40::position="<768, 648>" sink_40::dimensions="<192, 108>" \
sink_41::position="<1152, 648>" sink_41::dimensions="<192, 108>" \
sink_42::position="<1536, 648>" sink_42::dimensions="<192, 108>" \
sink_43::position="<0, 864>" sink_43::dimensions="<192, 108>" \
sink_44::position="<384, 864>" sink_44::dimensions="<192, 108>" \
sink_45::position="<768, 864>" sink_45::dimensions="<192, 108>" \
sink_46::position="<1152, 864>" sink_46::dimensions="<192, 108>" \
sink_47::position="<1536, 864>" sink_47::dimensions="<192, 108>" \
mixer. ! queue ! fpsdisplaysink sync=true signal-fps-measurements=true text-overlay=false video-sink="waylandsink enable-last-sample=false async=true sync=true fullscreen=true" \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_1 ! queue ! batch_1. split_1. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_2 ! queue ! batch_1. split_2. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_3 ! queue ! batch_1. split_3. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_4 ! queue ! batch_1. split_4. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_5 ! queue ! batch_1. split_5. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_6 ! queue ! batch_1. split_6. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_7 ! queue ! batch_1. split_7. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_8 ! queue ! batch_1. split_8. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_9 ! queue ! batch_2. split_9. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_10 ! queue ! batch_2. split_10. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_11 ! queue ! batch_2. split_11. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_12 ! queue ! batch_2. split_12. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_13 ! queue ! batch_2. split_13. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_14 ! queue ! batch_2. split_14. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_15 ! queue ! batch_2. split_15. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_16 ! queue ! batch_2. split_16. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_17 ! queue ! batch_3. split_17. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_18 ! queue ! batch_3. split_18. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_19 ! queue ! batch_3. split_19. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_20 ! queue ! batch_3. split_20. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_21 ! queue ! batch_3. split_21. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_22 ! queue ! batch_3. split_22. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_23 ! queue ! batch_3. split_23. ! queue ! mixer. \
filesrc location=/data/test_video_264_baseline_30min.mp4 ! qtdemux ! queue ! h264parse ! omxh264dec ! video/x-raw\(memory:GBM\),format=NV12,compression=ubwc ! queue ! tee name=split_24 ! queue ! batch_3. split_24. ! queue ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_1. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_2. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer. \
mldemux_3. ! queue ! qtimlvclassification threshold=51.0 results=5 module=mobilenet-tflite labels=/data/resnet101.labels ! queue ! video/x-raw,width=240,height=135 ! mixer.
```

