pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Thin compatibility facade over the singleton services.
// Existing panels keep using ShellState.* while the real state lives in
// DriftService / AudioService / MediaService / SystemService / NetworkService.
Singleton {
    id: st

    readonly property string scriptsDir: Quickshell.env("HOME") + "/.config/driftwm/scripts"

    // ── Overlay router ──────────────────────────────────────────────────────
    property bool controlOpen: false
    property bool dashboardOpen: false
    property bool minimapOpen: false
    property bool switcherOpen: false
    property bool powerOpen: false
    property bool cheatsheetOpen: false
    property bool launcherOpen: false
    property bool settingsOpen: false
    property bool notificationsOpen: false
    property bool lockRequested: false
    property var controlScreen: null
    property bool clockPopoverOpen: false
    property var clockPopoverScreen: null
    property bool mediaPopoverOpen: false
    property var mediaPopoverScreen: null
    property string expandedDrawer: "" // "" | "wifi" | "audio"

    // Lazy-load flags: once an overlay has been opened it stays warm.
    property bool dashboardLoaded: false
    property bool settingsLoaded: false
    property bool launcherLoaded: false
    property bool cheatsheetLoaded: false

    // OSD
    property bool osdVisible: false
    property bool osdInitialized: false
    property string osdMode: "volume"
    property bool zoomInitialized: false
    property bool layoutInitialized: false

    // ── DriftWM canvas (single source: DriftService) ────────────────────────
    readonly property var canvasWindows: DriftService.windows
    readonly property var canvasOutputs: DriftService.outputs
    readonly property var focusedWindow: DriftService.focusedWindow
    readonly property string activeOutputName: DriftService.activeOutputName
    readonly property var focusedScreen: DriftService.focusedScreen
    readonly property int camX: Math.round(DriftService.camX)
    readonly property int camY: Math.round(DriftService.camY)
    readonly property int zoomPct: DriftService.zoomPct
    readonly property string kbLayout: DriftService.layoutShort
    readonly property string activeBookmark: DriftService.activeBookmark

    function isFocusedScreen(screen) {
        if (!screen) return false;
        if (activeOutputName !== "") return screen.name === activeOutputName;
        return Quickshell.screens.length > 0 && screen.name === Quickshell.screens[0].name;
    }

    // ── Persistent bookmarks ────────────────────────────────────────────────
    readonly property var bookmarks: {
        const src = Config.bookmarks || [];
        const out = [];
        for (let i = 0; i < src.length; i++) {
            const b = src[i];
            if (!b) continue;
            const fallback = b.builtin ? (I18n.s[b.builtin] || b.id) : b.id;
            out.push({
                key: b.id,
                id: b.id,
                label: (b.label && b.label.length > 0) ? b.label : fallback,
                icon: b.icon || "󰓎",
                x: Number(b.x) || 0,
                y: Number(b.y) || 0
            });
        }
        return out;
    }

    function addBookmark(name, x, y) {
        const arr = (Config.bookmarks || []).slice();
        arr.push({ id: String(name), builtin: "", label: String(name), icon: "󰓎", x: Number(x) || 0, y: Number(y) || 0 });
        Config.bookmarks = arr;
        Config.save();
        DriftService.setBookmark(name, x, y);
    }

    function removeBookmark(id) {
        Config.bookmarks = (Config.bookmarks || []).filter(b => b && b.id !== id);
        Config.save();
        DriftService.deleteBookmark(id);
    }

    // ── Telemetry ───────────────────────────────────────────────────────────
    readonly property int cpuPct: SystemService.cpuPct
    readonly property int ramPct: SystemService.ramPct
    readonly property string ramTxt: SystemService.ramTxt
    readonly property int gpuLoad: SystemService.gpuLoad
    readonly property int gpuTemp: SystemService.gpuTemp
    readonly property string gpuVram: SystemService.gpuVram
    readonly property string gpuName: SystemService.gpuName
    readonly property string gpuVendor: SystemService.gpuVendor
    readonly property int diskPct: SystemService.diskPct
    readonly property string diskTxt: SystemService.diskTxt
    readonly property string uptime: SystemService.uptime

    // ── Audio ───────────────────────────────────────────────────────────────
    readonly property int volPct: AudioService.volPct
    readonly property bool isMuted: AudioService.muted
    readonly property var audioSinks: AudioService.sinks
    readonly property var audioStreams: AudioService.streams

    // ── Network ─────────────────────────────────────────────────────────────
    readonly property string netType: NetworkService.netType
    readonly property string netName: NetworkService.netName
    readonly property string netIp: NetworkService.netIp
    readonly property var wifiList: NetworkService.wifiList
    readonly property bool wifiScanning: NetworkService.scanning

    property bool wifiEnabled: NetworkService.wifiEnabled
    property bool _syncingWifi: false

    onWifiEnabledChanged: {
        if (_syncingWifi) return;
        if (wifiEnabled !== NetworkService.wifiEnabled) NetworkService.setWifiEnabled(wifiEnabled);
    }

    Connections {
        target: NetworkService
        function onWifiEnabledChanged() {
            st._syncingWifi = true;
            st.wifiEnabled = NetworkService.wifiEnabled;
            st._syncingWifi = false;
        }
    }

    function scanWifi() { NetworkService.scan(); }

    // ── Media ───────────────────────────────────────────────────────────────
    readonly property var activePlayer: MediaService.player

    // ── Notifications (native server) ───────────────────────────────────────
    readonly property int notifCount: NotificationService.count
    readonly property int notifUnread: NotificationService.unread
    property bool dndEnabled: NotificationService.dnd
    property bool _syncingDnd: false

    onDndEnabledChanged: {
        if (_syncingDnd) return;
        if (dndEnabled !== NotificationService.dnd) NotificationService.dnd = dndEnabled;
    }

    Connections {
        target: NotificationService
        function onDndChanged() {
            st._syncingDnd = true;
            st.dndEnabled = NotificationService.dnd;
            st._syncingDnd = false;
        }
    }

    function toggleDnd() { NotificationService.toggleDnd(); }
    function dismissAllNotifications() { NotificationService.dismissAll(); }
    function lockScreen() {
        closeAll();
        lockRequested = true;
    }

    // ── Clock ───────────────────────────────────────────────────────────────
    readonly property alias now: clockObj.date

    SystemClock {
        id: clockObj
        precision: Config.showClockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    // Auto-show OSD on audio, canvas zoom, or keyboard layout changes.
    onVolPctChanged: {
        if (osdInitialized) triggerOsd("volume");
        else osdInitialized = true;
    }
    onIsMutedChanged: {
        if (osdInitialized) triggerOsd("volume");
        else osdInitialized = true;
    }
    onZoomPctChanged: {
        if (zoomInitialized) triggerOsd("zoom");
        else zoomInitialized = true;
    }
    onKbLayoutChanged: {
        if (layoutInitialized && kbLayout !== "") triggerOsd("layout");
        else layoutInitialized = true;
    }

    // ── Overlay actions ─────────────────────────────────────────────────────
    function closeAll() {
        controlOpen = false;
        dashboardOpen = false;
        minimapOpen = false;
        switcherOpen = false;
        powerOpen = false;
        cheatsheetOpen = false;
        launcherOpen = false;
        settingsOpen = false;
        notificationsOpen = false;
        clockPopoverOpen = false;
        mediaPopoverOpen = false;
        expandedDrawer = "";
    }

    function toggleDashboard() {
        const next = !dashboardOpen;
        closeAll();
        if (!next) return;
        dashboardLoaded = true;
        DriftService.refresh();
        dashboardOpen = true;
    }

    function toggleSwitcher() {
        const next = !switcherOpen;
        closeAll();
        if (!next) return;
        DriftService.refresh();
        switcherOpen = true;
    }

    function toggleMinimap() {
        const next = !minimapOpen;
        closeAll();
        if (!next) return;
        DriftService.refresh();
        minimapOpen = true;
    }

    function togglePower() {
        const next = !powerOpen;
        closeAll();
        powerOpen = next;
    }

    function toggleLauncher() {
        const next = !launcherOpen;
        closeAll();
        if (!next) return;
        launcherLoaded = true;
        DriftService.refresh();
        launcherOpen = true;
    }

    function toggleSettings() {
        const next = !settingsOpen;
        closeAll();
        if (!next) return;
        settingsLoaded = true;
        settingsOpen = true;
    }

    function toggleCheatsheet() {
        const next = !cheatsheetOpen;
        closeAll();
        if (!next) return;
        cheatsheetLoaded = true;
        cheatsheetOpen = true;
    }

    function toggleNotifications() {
        const next = !notificationsOpen;
        closeAll();
        if (!next) return;
        NotificationService.markAllRead();
        notificationsOpen = true;
    }

    function toggleClockPopover(scr) {
        if (clockPopoverOpen && clockPopoverScreen === scr) {
            clockPopoverOpen = false;
            return;
        }
        closeAll();
        clockPopoverScreen = scr || focusedScreen;
        clockPopoverOpen = true;
    }

    function toggleMediaPopover(scr) {
        if (mediaPopoverOpen && mediaPopoverScreen === scr) {
            mediaPopoverOpen = false;
            return;
        }
        closeAll();
        mediaPopoverScreen = scr || focusedScreen;
        mediaPopoverOpen = true;
    }

    function toggleControl(scr) {
        if (controlOpen && controlScreen === scr) {
            controlOpen = false;
            return;
        }
        closeAll();
        controlScreen = scr || focusedScreen;
        controlOpen = true;
        NetworkService.refresh();
        if (expandedDrawer === "wifi") NetworkService.scan();
    }

    // ── OSD ─────────────────────────────────────────────────────────────────
    function triggerOsd(mode) {
        if (mode) osdMode = mode;
        osdVisible = true;
        osdHideTimer.restart();
    }

    Timer {
        id: osdHideTimer
        interval: 1650
        repeat: false
        onTriggered: st.osdVisible = false
    }

    // ── Audio actions ───────────────────────────────────────────────────────
    function setVolume(pct) {
        AudioService.setVolume(pct);
        triggerOsd("volume");
    }

    function toggleMute() {
        AudioService.toggleMute();
        triggerOsd("volume");
    }

    function setStreamVolume(streamId, pct) {
        AudioService.setStreamVolume(streamId, pct);
    }

    function toggleStreamMute(streamId) {
        AudioService.toggleStreamMute(streamId);
    }

    // ── Canvas actions ──────────────────────────────────────────────────────
    function jumpTo(x, y) { DriftService.jumpTo(x, y); }
    function focusWindowId(id) { DriftService.focusWindow(id); }
    function closeWindowId(id) { DriftService.closeWindow(id); }
    function moveWindowId(id, x, y) { DriftService.moveWindow(id, x, y); }
    function screenshotCanvas(path) { DriftService.screenshot(path); }

    // ── Periodic refresh for non-reactive panels ────────────────────────────
    function refreshSlow() {
        NetworkService.refresh();
        if (dashboardOpen) SystemService.refresh();
        if (controlOpen && expandedDrawer === "wifi") NetworkService.scan();
    }

    onDashboardOpenChanged: SystemService.setActive(dashboardOpen)

    // ── App glyphs ──────────────────────────────────────────────────────────
    function glyphForApp(appId) {
        const id = (appId || "").toLowerCase();
        if (id.includes("zen") || id.includes("firefox") || id.includes("librewolf")) return "󰈹";
        if (id.includes("chrom") || id.includes("brave") || id.includes("edge")) return "";
        if (id.includes("kitty") || id.includes("foot") || id.includes("alacritty") || id.includes("wezterm") || id.includes("ghostty")) return "";
        if (id.includes("emacs")) return "";
        if (id.includes("nvim") || id.includes("vim")) return "";
        if (id.includes("discord") || id.includes("vesktop") || id.includes("telegram")) return "󰙯";
        if (id.includes("steam")) return "󰓓";
        if (id.includes("spotify")) return "";
        if (id.includes("code") || id.includes("codium")) return "󰨞";
        if (id.includes("obs")) return "󰑋";
        if (id.includes("gimp")) return "󰏘";
        if (id.includes("nautilus") || id.includes("dolphin") || id.includes("yazi")) return "󰉋";
        if (id.includes("mpv") || id.includes("vlc")) return "󰎈";
        return "󰣆";
    }

    function debugState() {
        return JSON.stringify({
            outputs: canvasOutputs,
            active: activeOutputName,
            camera: [camX, camY],
            zoom: zoomPct,
            windows: canvasWindows.length,
            audio: volPct,
            net: netType,
            weather: WeatherService.available,
            lang: I18n.lang,
            overlays: {
                dashboard: dashboardOpen,
                launcher: launcherOpen,
                settings: settingsOpen,
                cheatsheet: cheatsheetOpen,
                minimap: minimapOpen,
                power: powerOpen,
                control: controlOpen,
                notifications: notificationsOpen,
                osd: osdVisible
            },
            notifCount: NotificationService.count,
            dnd: NotificationService.dnd,
            locked: lockRequested
        });
    }
}
