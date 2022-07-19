CORE_IMAGE_EXTRA_INSTALL += "${@bb.utils.contains('QRSDK', 'True', 'packagegroup-qti-qrsdk', '', d)}"
