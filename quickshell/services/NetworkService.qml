pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

// NetworkManager service (Wi-Fi + Ethernet) with a parsed scan list.
Singleton {
    id: net

    property string netType: "none"   // wifi | ethernet | none
    property string netName: ""
    property string netDevice: ""
    property string netIp: ""
    property bool wifiEnabled: true
    property bool scanning: false
    property var wifiList: []
    property int revision: 0

    function refresh() {
        if (!statusProc.running) statusProc.running = true;
    }

    function setWifiEnabled(v) {
        wifiEnabled = !!v;
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiEnabled ? "on" : "off"]);
        retryRefresh.start();
    }

    function scan() {
        if (scanProc.running) return;
        scanning = true;
        scanProc.running = true;
    }

    function connect(ssid, password) {
        if (!ssid) return;
        const args = ["nmcli", "dev", "wifi", "connect", String(ssid)];
        if (password) args.push("password", String(password));
        Quickshell.execDetached(args);
        retryRefresh.start();
    }

    function disconnect(name) {
        if (!name) return;
        Quickshell.execDetached(["nmcli", "connection", "down", String(name)]);
        retryRefresh.start();
    }

    // nmcli -t escapes ':' as '\:' — split only on unescaped separators.
    function _split(line) {
        const out = [];
        let cur = "";
        let esc = false;
        for (let i = 0; i < line.length; i++) {
            const ch = line[i];
            if (esc) { cur += ch; esc = false; }
            else if (ch === "\\") { esc = true; }
            else if (ch === ":") { out.push(cur); cur = ""; }
            else { cur += ch; }
        }
        out.push(cur);
        return out;
    }

    Component.onCompleted: refresh()

    Process {
        id: statusProc
        command: ["sh", "-c",
            "printf 'RADIO:'; nmcli radio wifi 2>/dev/null; " +
            "nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev status 2>/dev/null; " +
            "printf 'IP:'; hostname -I 2>/dev/null | awk '{print $1}'"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                let type = "none";
                let name = "";
                let device = "";
                let ip = "";
                let radio = net.wifiEnabled;

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i];
                    if (line.startsWith("RADIO:")) {
                        radio = line.slice(6).trim() === "enabled";
                    } else if (line.startsWith("IP:")) {
                        ip = line.slice(3).trim();
                    } else if (line.length > 0) {
                        const p = net._split(line);
                        if (p.length < 4) continue;
                        const devType = p[1];
                        const state = p[2];
                        if (state === "connected") {
                            if (devType === "wifi" && type !== "wifi") {
                                type = "wifi";
                                name = p[3] || "Wi-Fi";
                                device = p[0];
                            } else if (devType === "ethernet" && type === "none") {
                                type = "ethernet";
                                name = p[3] || "Ethernet";
                                device = p[0];
                            }
                        }
                    }
                }

                net.wifiEnabled = radio;
                net.netIp = ip;
                net.netType = type;
                net.netName = name;
                net.netDevice = device;
                net.revision++;
            }
        }
    }

    Process {
        id: scanProc
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list", "--rescan", "yes"]

        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {};
                const out = [];
                const lines = text.trim().split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const p = net._split(lines[i]);
                    if (p.length < 4) continue;
                    const ssid = p[1].trim();
                    if (!ssid || seen[ssid]) continue;
                    seen[ssid] = true;
                    out.push({
                        active: p[0].trim() === "*",
                        ssid: ssid,
                        signal: parseInt(p[2]) || 0,
                        sec: p[3].trim(),
                        secured: p[3].trim() !== "" && p[3].trim() !== "--"
                    });
                }
                out.sort((a, b) => (b.active - a.active) || (b.signal - a.signal));
                net.wifiList = out;
                net.scanning = false;
            }
        }

        onExited: net.scanning = false
    }

    Timer {
        id: retryRefresh
        interval: 500
        repeat: false
        onTriggered: net.refresh()
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: net.refresh()
    }
}
