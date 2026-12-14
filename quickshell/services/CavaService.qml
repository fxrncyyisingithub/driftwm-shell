pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

Singleton {
    id: cava

    property bool cavaInstalled: false
    property var bars: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

    readonly property bool isPlaying: MediaService.player !== null && MediaService.player.isPlaying
    readonly property bool visibleConsumer: ShellState.dashboardOpen || ShellState.mediaPopoverOpen || Config.barShowMedia
    readonly property bool active: cavaInstalled && isPlaying && visibleConsumer

    Process {
        id: checkBin
        command: ["sh", "-c", "command -v cava >/dev/null 2>&1"]
        running: true
        onExited: (code) => { cava.cavaInstalled = (code === 0); }
    }

    Process {
        id: cavaProc
        running: cava.active
        command: [
            "sh", "-c",
            "printf '[general]\\nframerate=30\\nbars=16\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\n' > /tmp/drift-cava.conf && exec cava -p /tmp/drift-cava.conf"
        ]

        stdout: SplitParser {
            onRead: (line) => {
                const parts = line.trim().split(";");
                const arr = [];
                for (let i = 0; i < 16; i++) {
                    const v = i < parts.length ? parseInt(parts[i], 10) : 0;
                    arr.push(isNaN(v) ? 0 : Math.max(0, Math.min(100, v)));
                }
                cava.bars = arr;
            }
        }

        onRunningChanged: {
            if (!running) {
                cava.bars = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
            }
        }
    }
}
