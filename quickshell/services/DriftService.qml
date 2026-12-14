pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

// Single source of truth for driftwm.
// Streams `driftwm msg subscribe --json` (one State object per line) instead of
// polling, with a low-frequency state poll as a safety net.
Singleton {
    id: drift

    readonly property string bin: "driftwm"

    property bool hasState: false
    property bool available: false
    property bool subscribeAlive: false
    property int lastUpdate: 0
    property int revision: 0

    property var camera: [0, 0]
    property real zoom: 1.0
    property string layout: ""
    property string layoutShort: ""
    property var windows: []
    property var outputs: []
    property var fullscreen: []
    property var pinned: []
    property string activeOutputName: ""
    property string activeBookmark: ""
    property var bookmarks: ({})
    property var cursor: ({})

    readonly property real camX: (Array.isArray(camera) && camera.length > 1) ? camera[0] : 0
    readonly property real camY: (Array.isArray(camera) && camera.length > 1) ? camera[1] : 0
    readonly property int zoomPct: Math.round(zoom * 100)

    readonly property var focusedOutput: {
        for (let i = 0; i < outputs.length; i++) {
            if (outputs[i] && outputs[i].active) return outputs[i];
        }
        return outputs.length > 0 ? outputs[0] : null;
    }

    readonly property var focusedScreen: {
        const name = activeOutputName;
        const screens = Quickshell.screens;
        if (name) {
            for (let i = 0; i < screens.length; i++) {
                if (screens[i].name === name) return screens[i];
            }
        }
        return screens.length > 0 ? screens[0] : null;
    }

    readonly property var focusedWindow: {
        for (let i = 0; i < windows.length; i++) {
            if (windows[i] && windows[i].focused) return windows[i];
        }
        return null;
    }

    readonly property var bookmarkList: {
        const out = [];
        const keys = Object.keys(bookmarks || {});
        for (let i = 0; i < keys.length; i++) {
            const v = bookmarks[keys[i]];
            if (Array.isArray(v) && v.length > 1) {
                out.push({ name: keys[i], x: v[0], y: v[1] });
            }
        }
        return out;
    }

    function screenFor(name) {
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === name) return screens[i];
        }
        return null;
    }

    // ── Parsing ─────────────────────────────────────────────────────────────
    function _stateFrom(obj) {
        if (!obj || typeof obj !== "object") return null;
        if (obj.Ok && obj.Ok.State) return obj.Ok.State;
        if (obj.State) return obj.State;
        if (obj.camera !== undefined && obj.windows !== undefined) return obj;
        return null;
    }

    function _onLine(line) {
        const trimmed = (line || "").trim();
        if (trimmed === "") return;
        subscribeAlive = true;
        let parsed = null;
        try { parsed = JSON.parse(trimmed); } catch (e) { return; }
        applyState(_stateFrom(parsed));
    }

    function applyState(state) {
        if (!state || typeof state !== "object") return;

        if (Array.isArray(state.camera) && state.camera.length > 1) {
            camera = [Number(state.camera[0]), Number(state.camera[1])];
        }
        if (typeof state.zoom === "number" && isFinite(state.zoom)) zoom = state.zoom;
        if (typeof state.layout === "string") layout = state.layout;
        if (typeof state.layout_short === "string") layoutShort = state.layout_short;
        if (typeof state.active_bookmark === "string") activeBookmark = state.active_bookmark;

        if (Array.isArray(state.windows)) {
            const wins = [];
            for (let i = 0; i < state.windows.length; i++) {
                const w = state.windows[i];
                if (!w) continue;
                const pos = Array.isArray(w.position) ? w.position : [0, 0];
                const size = Array.isArray(w.size) ? w.size : [0, 0];
                wins.push({
                    id: w.id,
                    appId: w.app_id || "",
                    app_id: w.app_id || "",
                    title: w.title || "",
                    x: Number(pos[0]) || 0,
                    y: Number(pos[1]) || 0,
                    w: Number(size[0]) || 0,
                    h: Number(size[1]) || 0,
                    position: pos,
                    size: size,
                    focused: !!w.is_focused,
                    active: !!w.is_focused,
                    widget: !!w.is_widget,
                    suspended: !!w.suspended,
                    mode: w.mode || "",
                    pid: w.pid || 0
                });
            }
            windows = wins;
        }

        if (Array.isArray(state.outputs)) {
            const outs = [];
            for (let i = 0; i < state.outputs.length; i++) {
                const o = state.outputs[i];
                if (!o) continue;
                const cam = Array.isArray(o.camera) ? o.camera : [0, 0];
                const size = Array.isArray(o.size) ? o.size : [0, 0];
                outs.push({
                    name: o.name || "",
                    camX: Number(cam[0]) || 0,
                    camY: Number(cam[1]) || 0,
                    camera: cam,
                    zoom: typeof o.zoom === "number" ? o.zoom : 1,
                    w: Number(size[0]) || 0,
                    h: Number(size[1]) || 0,
                    size: size,
                    active: !!o.active,
                    activeBookmark: o.active_bookmark || ""
                });
            }
            outputs = outs;

            let active = "";
            for (let i = 0; i < outs.length; i++) {
                if (outs[i].active) { active = outs[i].name; break; }
            }
            if (active === "" && outs.length > 0) {
                // No output flagged active: pick the one closest to the camera.
                let best = 1e30;
                for (let i = 0; i < outs.length; i++) {
                    const dx = outs[i].camX - camX;
                    const dy = outs[i].camY - camY;
                    const d = dx * dx + dy * dy;
                    if (d < best) { best = d; active = outs[i].name; }
                }
            }
            if (active !== "") activeOutputName = active;
        }

        if (Array.isArray(state.fullscreen)) fullscreen = state.fullscreen;
        if (Array.isArray(state.pinned)) pinned = state.pinned;

        hasState = true;
        available = true;
        lastUpdate = Date.now();
        revision++;
    }

    // ── Refresh ─────────────────────────────────────────────────────────────
    function refresh() {
        stateProc.running = true;
    }

    function refreshBookmarks() {
        bookmarkProc.running = true;
    }

    function refreshCursor() {
        cursorProc.running = true;
    }

    // ── Actions (fire-and-forget; the subscribe stream reflects the result) ─
    function _msg(args) {
        Quickshell.execDetached([bin, "msg"].concat(args));
    }

    function jumpTo(x, y) {
        _msg(["camera", String(Math.round(Number(x) || 0)), String(Math.round(Number(y) || 0))]);
    }

    function setZoom(level) {
        _msg(["zoom", String(Number(level) || 1)]);
    }

    function focusWindow(id) {
        if (id === undefined || id === null) return;
        _msg(["focus", "--id", String(id)]);
    }

    function closeWindow(id) {
        if (id === undefined || id === null) return;
        _msg(["close", "--id", String(id)]);
    }

    function moveWindow(id, x, y) {
        if (id === undefined || id === null) return;
        _msg(["move", "--id", String(id), String(Math.round(Number(x) || 0)), String(Math.round(Number(y) || 0))]);
    }

    function resizeWindow(id, w, h) {
        if (id === undefined || id === null) return;
        _msg(["resize", "--id", String(id), String(Math.round(Number(w) || 0)), String(Math.round(Number(h) || 0))]);
    }

    function setOpacity(id, value) {
        if (id === undefined || id === null) return;
        _msg(["opacity", "--id", String(id), String(Math.max(0, Math.min(1, Number(value) || 0)))]);
    }

    function pinWindow(id, on) {
        if (id === undefined || id === null) return;
        _msg(["pin", "--id", String(id), on ? "on" : "off"]);
    }

    function suspendWindow(id) {
        if (id === undefined || id === null) return;
        _msg(["suspend", "--id", String(id)]);
    }

    function relaunchWindow(id) {
        if (id === undefined || id === null) return;
        _msg(["relaunch", "--id", String(id)]);
    }

    function screenshot(path) {
        const args = ["screenshot"];
        if (path) args.push("-o", path);
        _msg(args);
    }

    function action(spec) {
        if (!spec) return;
        const parts = String(spec).split(/\s+/).filter(p => p.length > 0);
        _msg(["action"].concat(parts));
    }

    function setBookmark(name, x, y) {
        if (!name) return;
        _msg(["bookmark", String(name), String(Math.round(Number(x) || 0)), String(Math.round(Number(y) || 0))]);
        bookmarkRefresh.restart();
    }

    function deleteBookmark(name) {
        if (!name) return;
        _msg(["bookmark", String(name), "--delete"]);
        bookmarkRefresh.restart();
    }

    function goToBookmark(name) {
        if (!name) return;
        action("go-to-bookmark " + name);
    }

    // ── Processes ───────────────────────────────────────────────────────────
    Component.onCompleted: {
        refreshBookmarks();
        refreshCursor();
        refresh();
    }

    Process {
        id: subscribeProc
        command: [drift.bin, "msg", "subscribe", "--json"]
        running: true

        stdout: SplitParser {
            onRead: (line) => drift._onLine(line)
        }

        onExited: {
            drift.subscribeAlive = false;
            retryTimer.restart();
        }
    }

    Timer {
        id: retryTimer
        interval: 2500
        repeat: false
        onTriggered: subscribeProc.running = true
    }

    Process {
        id: stateProc
        command: [drift.bin, "msg", "--json", "state"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const root = JSON.parse(text);
                    drift.applyState(drift._stateFrom(root));
                } catch (e) {}
            }
        }
    }

    Process {
        id: bookmarkProc
        command: [drift.bin, "msg", "--json", "bookmark"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const root = JSON.parse(text);
                    const data = (root && root.Ok && root.Ok.Bookmarks) ? root.Ok.Bookmarks : null;
                    if (data && typeof data === "object") drift.bookmarks = data;
                } catch (e) {}
            }
        }
    }

    Process {
        id: cursorProc
        command: [drift.bin, "msg", "--json", "cursor"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const root = JSON.parse(text);
                    const c = (root && root.Ok && root.Ok.Cursor) ? root.Ok.Cursor : null;
                    if (c && typeof c === "object") drift.cursor = c;
                } catch (e) {}
            }
        }
    }

    Timer {
        id: bookmarkRefresh
        interval: 250
        repeat: false
        onTriggered: drift.refreshBookmarks()
    }

    // Safety net when the subscribe stream dies (compositor restart, etc.).
    Timer {
        interval: 4000
        running: true
        repeat: true
        onTriggered: if (!drift.subscribeAlive) drift.refresh()
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        onTriggered: {
            drift.available = drift.hasState && (Date.now() - drift.lastUpdate < 7000);
            if (!subscribeProc.running) retryTimer.restart();
        }
    }
}
