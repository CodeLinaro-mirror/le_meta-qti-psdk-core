import sys
import re
import os
import os.path
import io
import subprocess
import argparse
from concurrent.futures import ThreadPoolExecutor
import subprocess


class MultiVideoSession:
    SPACE = " "

    def __init__(self , settings) -> None:
        (screenWidth, screenHeight) = settings.screen_size.split('x')
        (sessionWidth, sessionHeight) = settings.session_size.split('x')
        self.background = {
            "VideoSessionNum" : settings.session_num,
            "SessionWidth" : int(sessionWidth),
            "SessionHeight" : int(sessionHeight),
            "ScreenWidth" : int(screenWidth),
            "ScreenHeight" : int(screenHeight),
            "Codec" : settings.codec,
            "Sample" : settings.filename
        }

        self.launcher = "gst-launch-1.0 --gst-debug-no-color -v"
        self.pipelines = list()

    def ensureLayout(self):
        sessionWidth = self.background['SessionWidth']
        sessionHeight = self.background['SessionHeight']
        screenWidth = self.background['ScreenWidth']
        screenHeight = self.background['ScreenHeight']

        numOfHorizontal = int(screenWidth / sessionWidth)
        numOfVertical = int(screenHeight / sessionHeight)
        totalSession = numOfHorizontal * numOfVertical
        print("Layout horizontal %d vertical %d video limitation %d" % (numOfHorizontal, numOfVertical, self.background['VideoSessionNum']))
        self.background['NumOfHorizontal'] = numOfHorizontal
        self.background['NumOfVertical'] = numOfVertical
        self.background['TotalSessionNum'] = totalSession

    def composePipeline(self, prefix, plugin, handler = lambda x : x):
        command = " ! ".join([prefix, handler(plugin)])
        return command

    def assembleSinglePipeline(self, posX, posY):
        codec = self.background["Codec"]
        sample = self.background["Sample"]
        sessionWidth = self.background['SessionWidth']
        sessionHeight = self.background['SessionHeight']
        parserMap = {"h264" : "h264parse", "h265" : "h265parse"}
        pipeline = "filesrc location=%s" % (sample)
        pipeline = self.composePipeline(pipeline, "qtdemux name=demux demux.")
        pipeline = self.composePipeline(pipeline, "queue")
        pipeline = self.composePipeline(pipeline, codec, lambda x : parserMap[x])
        pipeline = self.composePipeline(pipeline, "queue")
        pipeline = self.composePipeline(pipeline, "qtivdec turbo=yes")
        pipeline = self.composePipeline(pipeline, r"video/x-raw\(memory:GBM\),compression=ubwc")
        pipeline = self.composePipeline(pipeline, r"queue2 use-buffering=true max-size-buffers=20 max-size-bytes=0 low-watermark=0.04 high-watermark=0.05")
        pipeline = self.composePipeline(pipeline, "qtivtransform")
        pipeline = self.composePipeline(pipeline, fr"video/x-raw\(memory:GBM\),compression=ubwc,width={sessionWidth},height={sessionHeight},format=NV12")
        pipeline = self.composePipeline(pipeline, r"queue max-size-bytes=0")
        pipeline = self.composePipeline(pipeline, fr'fpsdisplaysink text-overlay=false video-sink="waylandsink x={posX} y={posY} width={sessionWidth} height={sessionHeight} max-lateness=40000000 qos=false enable-last-sample=false sync=false"')

        return pipeline

    def assemblePipelines(self):
        sessionNum = self.background['TotalSessionNum']
        numOfHorizontal = self.background['NumOfHorizontal']
        numOfVertical = self.background['NumOfVertical']
        sessionWidth = self.background['SessionWidth']
        sessionHeight = self.background['SessionHeight']
        for y in range(0, numOfVertical):   #row major
            for x in range(0, numOfHorizontal):
                posX = x * sessionWidth
                posY = y * sessionHeight
                self.pipelines.append(self.assembleSinglePipeline(posX, posY))

    def saveSessionResult(self, result, index, logFile):
        with open(logFile, "wb+") as fd:
            fd.write(b"stderr %d session\n" % index)
            fd.write(result.stderr)
            fd.write(b"stdout %d session\n" % index)
            fd.write(result.stdout)

    def analyseSessionResult(self, result, index):
        fpsPattern = "rendered: (?P<rendered>\d+), dropped: (?P<dropped>\d+), current: (?P<current>[\d.]+), average: (?P<average>[\d.]+)"

        dropped = 0
        rendered = 0
        average = 0
        minFps = -1
        maxFps = -1

        for line in io.TextIOWrapper(io.BytesIO(result.stdout)):
            matched = re.search(fpsPattern, line)
            if (matched):
                rendered = int(matched['rendered'])
                average = float(matched['average'])
                newDropped = int(matched['dropped'])
                if (newDropped > dropped):
                    dropped = newDropped
                newCurrent = float(matched['current'])
                if (minFps < 0):
                    minFps = newCurrent
                if (maxFps < 0):
                    maxFps = newCurrent
                if (minFps > newCurrent):
                    minFps = newCurrent
                if (maxFps < newCurrent):
                    maxFps = newCurrent

        print(f"{index} session rendered {rendered}, dropped {dropped}, min fps {minFps} max fps {maxFps} average fps {average}")

    def calculateFPS(self, result, index):
        self.analyseSessionResult(result, index)
        if not os.path.exists("/data/multi_video"):
            os.mkdirs("/data/multi_video", mode=0o755, exist_ok=True)
        logFilename = f"/data/multi_video/multi_video_log{index}.txt"
        self.saveSessionResult(result, index, logFilename)

    def setAffinity(self, pid, index):
        mask = range(0,8)
        if index < 10:
            mask = range(0,4)
        elif index < 20:
            mask = range(4,7)
        else:
            mask = range(7,8)
        os.sched_setaffinity(pid, mask)
        print(f"pid {pid} {os.sched_getaffinity(pid)}")

    def getCpuset(self, index):
        if index < 6:
            cpuset = "0-3"
        elif index < 18:
            cpuset = "4-6"
        else:
            cpuset = "7"

        return cpuset

    class Result():
        def __init__(self, stdout, stderr) -> None:
            self.stdout = stdout
            self.stderr = stderr

    def runSingleCommands(self, pipeline, index):
        envSettings = {"XDG_RUNTIME_DIR" : "/run/user/root"}
        tasksetCmd = f"taskset -c {self.getCpuset(index)}"
        cmd = self.SPACE.join([tasksetCmd, self.launcher, pipeline])
        print(cmd)
        completed = subprocess.Popen(cmd, shell=True, env=envSettings, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        (stdout, stderr) = completed.communicate()
        result = MultiVideoSession.Result(stdout, stderr)
        self.calculateFPS(result, index)

    def startMonitor(self):
        print("startMonitor")
        cmd = "nohup /data/local/tmp/ctlogger -c /data/local/tmp/ctlogger.conf -o /data/local/tmp/tsens_logger.csv"
        self.monitor = subprocess.Popen(cmd, shell=True)

    def stopMonitor(self):
        print("stopMoniter")
        self.monitor.terminate()
        try:
            self.monitor.wait(2)
        except subprocess.TimeoutExpired as e:
            self.monitor.wait(5)

    def start(self):
        self.ensureLayout()
        self.assemblePipelines()
        totalSession = self.background['TotalSessionNum']
        forceSession = self.background['VideoSessionNum']
        sessionNum = min(totalSession, forceSession)
        with ThreadPoolExecutor(max_workers=25) as executor:
            print(f"SessionNum {sessionNum}")

            for i in range(0, sessionNum):
                future = executor.submit(MultiVideoSession.runSingleCommands, self, self.pipelines[i], i)

def showMultiVideoSession(argv):
    parser = argparse.ArgumentParser(prog=__file__)
    parser.add_argument('filename', help='The sample file for multi video session')
    parser.add_argument('--codec', default='h264', help='support h264 h265')
    parser.add_argument('--session_num', default=24, type=int)
    parser.add_argument('--screen_size', default='1920x1080', help='Tell screen size, default 1920x1080')
    parser.add_argument('--session_size', default='320x270', help='Set session size, default 320x270')
    settings = parser.parse_args()

    MultiVideoSession(settings).start()


def cleanLogs():
    ftraceLog = "/sys/kernel/debug/tracing/tracing_on"
    vpuLog = "/sys/kernel/debug/msm_vidc/debug_level"

    with open(ftraceLog, "w") as fd:
        fd.write("0")

    with open(vpuLog, "w") as fd:
        fd.write("0x20181001")

    ftraceEnabled = "0"
    with open(ftraceLog, "r") as fd:
        ftraceEnabled = fd.read().strip()

    vpuDebugLevel = "0x20181001"
    with open(vpuLog, "r") as fd:
        vpuDebugLevel = fd.read().strip()

    print(f"set tracing_on {ftraceEnabled} vpuDebugLevel {vpuDebugLevel}")

def prepareVPUClock():
    #Although qtivdec is set with turbo, but vpu still can scale down clock.
    #so force VPU clock to max value.
    path = "/sys/kernel/debug/msm_vidc/core_clock_voting"
    maxClock = 444000000
    clock = 0
    with open(path, "r") as fd:
        clock = int(fd.read())

    if clock < maxClock:
        with open(path, "w") as fd:
            clock = maxClock
            fd.write(clock.__str__())
    print(f"set VPU clock to {clock}")

def prepareSchedPolicy(policy):
    mini = os.sched_get_priority_min(policy)
    maxi = os.sched_get_priority_max(policy)
    prio = ((mini + maxi)/2).__int__()
    param = os.sched_param(prio)
    interval = 0
    if policy == os.SCHED_RR:
        interval = os.sched_rr_get_interval(0)
    print(f"set scheduler policy {policy} {mini} {maxi} {prio} {interval}")
    os.sched_setscheduler(0, policy, param)

def preparePriority(priority):
    nice = os.nice(priority)
    with open("/proc/self/autogroup", "w") as fd:
        fd.write(priority.__str__())
    print(f"set nice and autogroup with {priority}")

if __name__ == "__main__":
    cleanLogs()
    prepareVPUClock()
    policy = os.SCHED_BATCH
    prepareSchedPolicy(policy)
    priority = -5
    preparePriority(priority)
    showMultiVideoSession(sys.argv[1])