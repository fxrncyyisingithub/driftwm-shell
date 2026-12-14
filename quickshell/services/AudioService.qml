pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import ".."

// Native PipeWire audio service.
// Uses Quickshell.Services.Pipewire for the default sink/source, per-app
// streams and default-output switching. A wpctl fallback keeps the volume OSD
// usable if the PipeWire service is not ready yet.
Singleton {
    id: audio

    readonly property var audioNode: Pipewire.defaultAudioSink
    readonly property var sourceNode: Pipewire.defaultAudioSource
    readonly property var sinkAudio: audioNode ? audioNode.audio : null
    readonly property var sourceAudio: sourceNode ? sourceNode.audio : null
    readonly property bool nativeReady: Pipewire.ready && !!sinkAudio

    // Bumped periodically so QML re-reads live per-node volumes.
    property int revision: 0

    readonly property real volume: (sinkAudio && sinkAudio.volume !== undefined) ? sinkAudio.volume : (fbVol / 100)
    readonly property bool muted: sinkAudio ? sinkAudio.muted : fbMuted
    readonly property int volPct: Math.round(Math.max(0, Math.min(1.5, volume)) * 100)

    readonly property real sourceVolume: (sourceAudio && sourceAudio.volume !== undefined) ? sourceAudio.volume : 0
    readonly property bool sourceMuted: sourceAudio ? sourceAudio.muted : false

    // ── wpctl fallback ──────────────────────────────────────────────────────
    property int fbVol: 50
    property bool fbMuted: false

    function _clamp(v) { return Math.max(0, Math.min(1.5, v)); }

    function setVolume(pct) {
        const target = _clamp((Number(pct) || 0) / 100);
        if (sinkAudio) {
            sinkAudio.volume = target;
        } else {
            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", target.toFixed(2)]);
        }
    }

    function toggleMute() {
        if (sinkAudio) {
            sinkAudio.muted = !sinkAudio.muted;
        } else {
            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        }
    }

    function setMicMuted(v) {
        if (sourceAudio) sourceAudio.muted = !!v;
        else Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", v ? "1" : "0"]);
    }

    function toggleMicMute() {
        if (sourceAudio) sourceAudio.muted = !sourceAudio.muted;
        else Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]);
    }

    // ── Nodes ───────────────────────────────────────────────────────────────
    function _nodes() {
        return Pipewire.nodes ? Pipewire.nodes.values : [];
    }

    function _streamName(n) {
        const p = n.properties || {};
        return p["application.name"] || p["media.name"] || n.description || n.name || "App";
    }

    function findNode(id) {
        const nodes = _nodes();
        for (let i = 0; i < nodes.length; i++) {
            if (nodes[i] && nodes[i].id === id) return nodes[i];
        }
        return null;
    }

    readonly property var streams: {
        audio.revision; // dependency for live volumes
        const out = [];
        const nodes = _nodes();
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (!n || !n.isStream || !n.audio) continue;
            out.push({
                id: n.id,
                node: n,
                name: _streamName(n),
                desc: n.description || n.name || "",
                appId: (n.properties && n.properties["application.process.binary"]) || "",
                vol: Math.round(Math.max(0, Math.min(1.5, n.audio.volume)) * 100),
                muted: !!n.audio.muted
            });
        }
        out.sort((a, b) => a.name.localeCompare(b.name));
        return out;
    }

    readonly property var sinks: {
        audio.revision;
        const out = [];
        const nodes = _nodes();
        for (let i = 0; i < nodes.length; i++) {
            const n = nodes[i];
            if (!n || !n.isSink || !n.audio) continue;
            out.push({
                id: n.id,
                node: n,
                name: n.name || "",
                desc: n.description || n.nickname || n.name || "",
                active: n === Pipewire.defaultAudioSink
            });
        }
        return out;
    }

    function setStreamVolume(id, pct) {
        const n = findNode(id);
        if (n && n.audio) n.audio.volume = _clamp((Number(pct) || 0) / 100);
    }

    function toggleStreamMute(id) {
        const n = findNode(id);
        if (n && n.audio) n.audio.muted = !n.audio.muted;
    }

    function setDefaultSink(name) {
        const nodes = _nodes();
        for (let i = 0; i < nodes.length; i++) {
            if (nodes[i] && nodes[i].name === name && nodes[i].isSink) {
                Pipewire.preferredDefaultAudioSink = nodes[i];
                return;
            }
        }
    }

    function setDefaultSource(name) {
        const nodes = _nodes();
        for (let i = 0; i < nodes.length; i++) {
            if (nodes[i] && nodes[i].name === name && !nodes[i].isSink && !nodes[i].isStream) {
                Pipewire.preferredDefaultAudioSource = nodes[i];
                return;
            }
        }
    }

    function setSourceVolume(pct) {
        if (sourceAudio) sourceAudio.volume = _clamp((Number(pct) || 0) / 100);
    }

    // Nodes only expose live properties once tracked.
    PwObjectTracker {
        objects: Pipewire.nodes ? Pipewire.nodes.values : []
    }

    Timer {
        interval: 750
        running: true
        repeat: true
        onTriggered: {
            if (Pipewire.ready) audio.revision++;
        }
    }

    // Fallback volume reader (only while native PipeWire is not ready).
    Process {
        id: fbVolProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: !audio.nativeReady

        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/Volume:\s*([\d.]+)/);
                if (m) audio.fbVol = Math.round(parseFloat(m[1]) * 100);
                audio.fbMuted = text.indexOf("[MUTED]") !== -1;
            }
        }
    }

    Timer {
        interval: 2000
        running: !audio.nativeReady
        repeat: true
        onTriggered: fbVolProc.running = true
    }
}
