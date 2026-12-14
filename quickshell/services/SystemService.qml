pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

// CPU / RAM / GPU / disk / uptime telemetry.
// The collector script is vendor-agnostic (nvidia-smi, amdgpu sysfs, i915/xe
// hwmon) and only runs while a consumer asks for it.
Singleton {
    id: sys

    readonly property string scriptsDir: Quickshell.env("HOME") + "/.config/driftwm/scripts"

    property bool active: false
    property bool ready: false

    property int cpuPct: 0
    property int ramPct: 0
    property string ramTxt: "0/0G"
    property int gpuLoad: 0
    property int gpuTemp: 0
    property string gpuVram: "N/A"
    property string gpuName: ""
    property string gpuVendor: ""
    property int diskPct: 0
    property string diskTxt: ""
    property string uptime: "0m"
    property real load1: 0
    property real load5: 0
    property real load15: 0

    function refresh() {
        if (!proc.running) proc.running = true;
    }

    function setActive(v) {
        active = !!v;
        if (active) refresh();
    }

    Component.onCompleted: refresh()

    Process {
        id: proc
        command: ["python3", sys.scriptsDir + "/sys-info.py"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    sys.cpuPct = d.cpu || 0;
                    sys.ramPct = d.ram_pct || 0;
                    sys.ramTxt = d.ram_txt || "";
                    sys.gpuLoad = d.gpu_load || 0;
                    sys.gpuTemp = d.gpu_temp || 0;
                    sys.gpuVram = d.gpu_vram || "N/A";
                    sys.gpuName = d.gpu_name || "";
                    sys.gpuVendor = d.gpu_vendor || "";
                    sys.diskPct = d.disk_pct || 0;
                    sys.diskTxt = d.disk_txt || "";
                    sys.uptime = d.uptime || "";
                    sys.load1 = d.load?.[0] || 0;
                    sys.load5 = d.load?.[1] || 0;
                    sys.load15 = d.load?.[2] || 0;
                    sys.ready = true;
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 2200
        repeat: true
        running: sys.active
        onTriggered: sys.refresh()
    }
}
