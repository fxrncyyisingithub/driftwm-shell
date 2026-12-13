pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    id: st

    readonly property string scriptsDir: Quickshell.env("HOME") + "/.config/driftwm/scripts"

    // === OVERLAY ROUTER ===
    property bool controlOpen: false
    property bool dashboardOpen: false
    property bool minimapOpen: false
    property bool powerOpen: false
    property bool cheatsheetOpen: false
    property bool launcherOpen: false
    property var controlScreen: null
    property string expandedDrawer: "" // "" | "wifi" | "audio"

    // OSD Nativo
    property bool osdVisible: false
    property bool osdInitialized: false

    // === DRIFTWM CANVAS STATE ===
    property int camX: 0
    property int camY: 0
    property int zoomPct: 100
    property string kbLayout: "us"
    property string activeOutputName: ""
    property var canvasWindows: []  // [{id, appId, x, y, w, h, title, active}]
    property var canvasOutputs: []  // [{name, camX, camY, zoom, w, h, active}]

    readonly property var bookmarks: [
        { key: "1", label: I18n.s.bmHome,  icon: "󰋜", x: 0,     y: 0 },
        { key: "2", label: I18n.s.bmCode,  icon: "󰅩", x: 2400,  y: 0 },
        { key: "3", label: I18n.s.bmWeb,   icon: "󰖟", x: 0,     y: -1600 },
        { key: "4", label: I18n.s.bmMedia, icon: "󰎈", x: -2400, y: 0 }
    ]

    readonly property var focusedScreen: {
        const list = Quickshell.screens;
        for (let i = 0; i < list.length; i++) {
            if (list[i].name === activeOutputName) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    // === HARDWARE TELEMETRY ===
    property int cpuPct: 0
    property int ramPct: 0
    property string ramTxt: "0/32G"
    property int gpuLoad: 0
    property int gpuTemp: 0
    property string gpuVram: "0/12G"
    property int diskPct: 0
    property string uptime: "0m"

    // === AUDIO (MASTER + PER-APP STREAMS + SINKS) ===
    property int volPct: 50
    property bool isMuted: false
    property var audioSinks: []
    property var audioStreams: []

    // === NETWORK ===
    property string netType: "none"
    property string netName: "Offline"
    property string netIp: ""
    property bool wifiEnabled: true
    property var wifiList: []

    // === NOTIFICATIONS & CLOCK ===
    property bool dndEnabled: false
    property alias now: clockObj.date

    // === NATIVE MPRIS ===
    readonly property var activePlayer: {
        const list = Mpris.players.values;
        if (!list || list.length === 0) return null;
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying) return list[i];
        }
        return list[0];
    }

    function closeAll() {
        controlOpen = false;
        dashboardOpen = false;
        minimapOpen = false;
        powerOpen = false;
        cheatsheetOpen = false;
        launcherOpen = false;
    }

    function toggleDashboard() {
        const next = !dashboardOpen;
        closeAll();
        dashboardOpen = next;
        if (next) refreshSlow();
    }

    function toggleMinimap() {
        const next = !minimapOpen;
        closeAll();
        minimapOpen = next;
    }

    function togglePower() {
        const next = !powerOpen;
        closeAll();
        powerOpen = next;
    }

    function toggleLauncher() {
        const next = !launcherOpen;
        closeAll();
        launcherOpen = next;
    }

    function toggleCheatsheet() {
        const next = !cheatsheetOpen;
        closeAll();
        cheatsheetOpen = next;
    }

    function toggleControl(scr) {
        if (controlOpen && controlScreen === scr) {
            controlOpen = false;
        } else {
            closeAll();
            controlScreen = scr || focusedScreen;
            controlOpen = true;
            refreshSlow();
            wifiScanProc.running = true;
        }
    }

    function triggerOsd() {
        volProc.running = true;
        osdVisible = true;
        osdHideTimer.restart();
    }

    function setVolume(pct) {
        const clamped = Math.max(0, Math.min(150, Math.round(pct)));
        volPct = clamped;
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (clamped / 100.0).toFixed(2)]);
        osdVisible = true;
        osdHideTimer.restart();
    }

    function toggleMute() {
        isMuted = !isMuted;
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        osdVisible = true;
        osdHideTimer.restart();
    }

    function setStreamVolume(streamId, pct) {
        const clamped = Math.max(0, Math.min(150, Math.round(pct)));
        Quickshell.execDetached(["pactl", "set-sink-input-volume", String(streamId), clamped + "%"]);
        audioProc.running = true;
    }

    function toggleStreamMute(streamId) {
        Quickshell.execDetached(["pactl", "set-sink-input-mute", String(streamId), "toggle"]);
        audioProc.running = true;
    }

    function jumpTo(x, y) {
        Quickshell.execDetached(["driftwm", "msg", "camera", String(Math.round(x)), String(Math.round(y))]);
    }

    function focusWindowId(id) {
        Quickshell.execDetached(["driftwm", "msg", "focus", "--id", String(id)]);
    }

    function glyphForApp(appId) {
        const id = (appId || "").toLowerCase();
        if (id.includes("zen") || id.includes("firefox") || id.includes("librewolf")) return "󰈹";
        if (id.includes("chrom") || id.includes("brave")) return "";
        if (id.includes("kitty") || id.includes("foot") || id.includes("alacritty") || id.includes("wezterm")) return "";
        if (id.includes("emacs")) return "";
        if (id.includes("nvim") || id.includes("vim")) return "";
        if (id.includes("discord") || id.includes("vesktop")) return "󰙯";
        if (id.includes("steam")) return "󰓓";
        if (id.includes("spotify")) return "";
        return "󰣆";
    }

    function refreshSlow() {
        volProc.running = true;
        audioProc.running = true;
        netProc.running = true;
        dndProc.running = true;
        if (dashboardOpen) sysProc.running = true;
        if (controlOpen && expandedDrawer === "wifi") wifiScanProc.running = true;
    }

    SystemClock {
        id: clockObj
        precision: SystemClock.Minutes
    }

    Timer {
        id: osdHideTimer
        interval: 1650
        repeat: false
        onTriggered: st.osdVisible = false
    }

    // Avanza la barra di progresso MPRIS ogni secondo durante la riproduzione
    Timer {
        interval: 1000
        running: st.activePlayer !== null && st.activePlayer.isPlaying && (st.dashboardOpen || st.controlOpen)
        repeat: true
        onTriggered: if (st.activePlayer) st.activePlayer.positionChanged()
    }

    // 1. DriftWM State Parser (Windows + Outputs + Camera + Zoom + Layout)
    Process {
        id: driftProc
        command: ["driftwm", "msg", "state"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n");
                let section = "";
                const wins = [];
                const outs = [];

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (line.startsWith("camera ")) {
                        const m = line.match(/camera\s+([-\d.]+)\s+([-\d.]+)/);
                        if (m) {
                            st.camX = Math.round(parseFloat(m[1]));
                            st.camY = Math.round(parseFloat(m[2]));
                        }
                    } else if (line.startsWith("zoom ")) {
                        const m = line.match(/zoom\s+([-\d.]+)/);
                        if (m) st.zoomPct = Math.round(parseFloat(m[1]) * 100);
                    } else if (line.startsWith("layout ")) {
                        const m = line.match(/\(([^)]+)\)\s*$/);
                        st.kbLayout = m ? m[1] : line.slice(7).trim();
                    } else if (line.startsWith("windows ")) {
                        section = "windows";
                    } else if (line.startsWith("outputs ")) {
                        section = "outputs";
                    } else if (/^(fullscreen|pinned|layers|canvas-layers)\b/.test(line)) {
                        section = "";
                    } else if (section === "windows") {
                        const wm = line.match(/^\s*(-)?\s*#(\d+)\s+(\S+)\s+\[([-\d.]+),\s*([-\d.]+)\]\s+(\d+)x(\d+)\s+"(.*)"/);
                        if (wm) {
                            wins.push({
                                active: wm[1] === "-",
                                id: parseInt(wm[2]),
                                appId: wm[3],
                                x: parseFloat(wm[4]),
                                y: parseFloat(wm[5]),
                                w: parseFloat(wm[6]),
                                h: parseFloat(wm[7]),
                                title: wm[8]
                            });
                        }
                    } else if (section === "outputs") {
                        const om = line.match(/^\s*(-)?\s*(\S+)\s+camera\s+([-\d.]+)\s+([-\d.]+)\s+zoom\s+([-\d.]+)\s+(\d+)x(\d+)/);
                        if (om) {
                            const isAct = om[1] === "-";
                            if (isAct) st.activeOutputName = om[2];
                            outs.push({
                                active: isAct,
                                name: om[2],
                                camX: parseFloat(om[3]),
                                camY: parseFloat(om[4]),
                                zoom: Math.max(0.05, parseFloat(om[5])),
                                w: parseFloat(om[6]),
                                h: parseFloat(om[7])
                            });
                        }
                    }
                }
                st.canvasWindows = wins;
                st.canvasOutputs = outs;
            }
        }
    }

    // 2. Telemetria Hardware (CPU / RAM / GPU RTX / Disk / Uptime)
    Process {
        id: sysProc
        command: [st.scriptsDir + "/sys-info.py"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    st.cpuPct = d.cpu || 0;
                    st.ramPct = d.ram_pct || 0;
                    st.ramTxt = d.ram_txt || "";
                    st.gpuLoad = d.gpu_load || 0;
                    st.gpuTemp = d.gpu_temp || 0;
                    st.gpuVram = d.gpu_vram || "N/A";
                    st.diskPct = d.disk_pct || 0;
                    st.uptime = d.uptime || "";
                } catch (e) {}
            }
        }
    }

    // 3. Master Volume
    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const m = this.text.match(/Volume:\s*([\d.]+)/);
                const nextVol = m ? Math.round(parseFloat(m[1]) * 100) : st.volPct;
                const nextMute = this.text.indexOf("[MUTED]") !== -1;
                if (st.osdInitialized && (nextVol !== st.volPct || nextMute !== st.isMuted)) {
                    st.osdVisible = true;
                    osdHideTimer.restart();
                }
                st.volPct = nextVol;
                st.isMuted = nextMute;
                st.osdInitialized = true;
            }
        }
    }

    // 4. PipeWire Sinks & Per-App Streams
    Process {
        id: audioProc
        command: [st.scriptsDir + "/audio-info.py"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text);
                    st.audioSinks = d.sinks || [];
                    st.audioStreams = d.streams || [];
                } catch (e) {}
            }
        }
    }

    // 5. NetworkManager Status
    Process {
        id: netProc
        command: ["sh", "-c", "echo \"RADIO:$(nmcli radio wifi 2>/dev/null)\"; nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev 2>/dev/null; echo \"IP:$(hostname -I 2>/dev/null | awk '{print $1}')\""]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                let found = false;
                for (const line of lines) {
                    if (line.startsWith("RADIO:")) {
                        st.wifiEnabled = line.slice(6).trim() === "enabled";
                    } else if (line.startsWith("IP:")) {
                        st.netIp = line.slice(3).trim();
                    } else {
                        const p = line.split(":");
                        if (p.length >= 4 && p[2] === "connected") {
                            if (p[1] === "wifi") {
                                st.netType = "wifi";
                                st.netName = p[3] || "Wi-Fi";
                                found = true;
                                break;
                            } else if (p[1] === "ethernet" && !found) {
                                st.netType = "ethernet";
                                st.netName = "Ethernet";
                                found = true;
                            }
                        }
                    }
                }
                if (!found) {
                    st.netType = "none";
                    st.netName = st.wifiEnabled ? I18n.s.offline : I18n.s.wifiOff;
                }
            }
        }
    }

    // 6. Wi-Fi Scan
    Process {
        id: wifiScanProc
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "no"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {};
                const res = [];
                for (const line of this.text.trim().split("\n")) {
                    const p = line.split(":");
                    if (p.length < 4) continue;
                    const ssid = p[1].trim();
                    if (!ssid || seen[ssid]) continue;
                    seen[ssid] = true;
                    res.push({
                        active: p[0].trim() === "*",
                        ssid: ssid,
                        signal: parseInt(p[2]) || 0,
                        sec: p[3].trim()
                    });
                    if (res.length >= 5) break;
                }
                st.wifiList = res;
            }
        }
    }

    // 7. SwayNC DND
    Process {
        id: dndProc
        command: ["sh", "-c", "swaync-client -D 2>/dev/null || echo false"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: st.dndEnabled = this.text.trim() === "true"
        }
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: driftProc.running = true
    }

    Timer {
        interval: 2200
        running: true
        repeat: true
        onTriggered: st.refreshSlow()
    }
}
