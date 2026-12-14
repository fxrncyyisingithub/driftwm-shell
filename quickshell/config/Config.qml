pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Persistent shell configuration.
// Every key has a schema default here; settings.json is merged on load and
// unknown/invalid values are ignored so a partial file can never brick the shell.
Singleton {
    id: cfg

    // ── Identity ────────────────────────────────────────────────────────────
    property string logoGlyph: "󰣇"
    property string customHost: ""

    // ── Typography (dual: UI sans + mono) ───────────────────────────────────
    property string uiFont: "Inter"
    property string monoFont: "JetBrainsMono Nerd Font"
    property alias fontFamily: cfg.uiFont // legacy name used by older panels

    // ── Surface ─────────────────────────────────────────────────────────────
    property int cardRadius: 28
    property real surfaceOpacity: 0.94
    property bool animationsEnabled: true
    property bool syncMatugen: true

    // ── Palette / Matugen ───────────────────────────────────────────────────
    property string language: "auto"          // auto | it | en
    property string matugenScheme: "scheme-tonal-spot"
    property string matugenMode: "dark"
    property string matugenSource: ""         // hex or wallpaper path

    // ── Bar ─────────────────────────────────────────────────────────────────
    property string barPosition: "top"        // top | bottom
    property int barHeight: 54
    property bool barShowLogo: true
    property bool barShowBookmarks: true
    property bool barShowTasks: true
    property bool barShowMedia: true
    property bool barShowCanvas: true
    property bool barShowTray: true
    property bool barShowStatus: true
    property bool barLogoRight: false
    property bool showClockSeconds: false
    property string clockFormat: "HH:mm"

    // ── Launcher ────────────────────────────────────────────────────────────
    property int launcherWidth: 580
    property int launcherMaxRows: 7
    property bool launcherShowSubtitles: true

    // ── Notifications / lockscreen ──────────────────────────────────────────
    property bool notificationsShowHistory: true
    property int notificationsTimeout: 5000
    property bool lockBlur: true
    property bool lockShowMedia: true

    // ── Canvas / shader studio ──────────────────────────────────────────────
    property bool shaderEco: false
    property real shaderSpeed: 1.0
    property real shaderStarIntensity: 1.0
    property real shaderStarDensity: 1.0
    property string shaderPreset: "deep-space"
    property bool minimapFollow: true

    // ── Weather ─────────────────────────────────────────────────────────────
    property bool weatherEnabled: true
    property int weatherRefreshMinutes: 15

    // ── Bookmarks (persistent, user-editable) ───────────────────────────────
    // builtin = I18n dictionary key used when label is empty.
    property var bookmarks: [
        { id: "1", builtin: "bmHome",  label: "", icon: "󰋜", x: 0,     y: 0 },
        { id: "2", builtin: "bmCode",  label: "", icon: "󰅩", x: 2400,  y: 0 },
        { id: "3", builtin: "bmWeb",   label: "", icon: "󰖟", x: 0,     y: -1600 },
        { id: "4", builtin: "bmMedia", label: "", icon: "󰎈", x: -2400, y: 0 }
    ]

    readonly property string configPath: Quickshell.env("HOME") + "/.config/quickshell/settings.json"
    property bool _saving: false

    FileView {
        id: cfgFile
        path: cfg.configPath
        watchChanges: true
        printErrors: false
        onFileChanged: if (!cfg._saving) reload()
        onLoaded: cfg.apply(text())
        onSaved: cfg._saving = false
        onSaveFailed: cfg._saving = false
    }

    Timer {
        id: saveGuard
        interval: 1200
        onTriggered: cfg._saving = false
    }

    // ── Schema helpers ──────────────────────────────────────────────────────
    function _str(v, fb) { return typeof v === "string" ? v : fb; }
    function _num(v, fb) { return (typeof v === "number" && isFinite(v)) ? v : fb; }
    function _bool(v, fb) { return typeof v === "boolean" ? v : fb; }

    function apply(raw) {
        let d = null;
        try { d = JSON.parse(raw || "{}"); } catch (e) { return; }
        if (!d || typeof d !== "object") return;

        logoGlyph = _str(d.logoGlyph, logoGlyph);
        customHost = _str(d.customHost, customHost);

        // Migrate the old single-font config into the mono slot.
        if (typeof d.uiFont === "string") uiFont = d.uiFont;
        if (typeof d.monoFont === "string") monoFont = d.monoFont;
        else if (typeof d.fontFamily === "string" && /mono|nerd|code/i.test(d.fontFamily)) monoFont = d.fontFamily;

        cardRadius = _num(d.cardRadius, cardRadius);
        surfaceOpacity = _num(d.surfaceOpacity, surfaceOpacity);
        animationsEnabled = _bool(d.animationsEnabled, animationsEnabled);
        syncMatugen = _bool(d.syncMatugen, syncMatugen);

        language = _str(d.language, language);
        matugenScheme = _str(d.matugenScheme, matugenScheme);
        matugenMode = _str(d.matugenMode, matugenMode);
        matugenSource = _str(d.matugenSource, matugenSource);

        barPosition = _str(d.barPosition, barPosition);
        barHeight = _num(d.barHeight, barHeight);
        barShowLogo = _bool(d.barShowLogo, barShowLogo);
        barShowBookmarks = _bool(d.barShowBookmarks, barShowBookmarks);
        barShowTasks = _bool(d.barShowTasks, barShowTasks);
        barShowMedia = _bool(d.barShowMedia, barShowMedia);
        barShowCanvas = _bool(d.barShowCanvas, barShowCanvas);
        barShowTray = _bool(d.barShowTray, barShowTray);
        barShowStatus = _bool(d.barShowStatus, barShowStatus);
        barLogoRight = _bool(d.barLogoRight, barLogoRight);
        showClockSeconds = _bool(d.showClockSeconds, showClockSeconds);
        clockFormat = _str(d.clockFormat, clockFormat);

        launcherWidth = _num(d.launcherWidth, launcherWidth);
        launcherMaxRows = _num(d.launcherMaxRows, launcherMaxRows);
        launcherShowSubtitles = _bool(d.launcherShowSubtitles, launcherShowSubtitles);

        notificationsShowHistory = _bool(d.notificationsShowHistory, notificationsShowHistory);
        notificationsTimeout = _num(d.notificationsTimeout, notificationsTimeout);
        lockBlur = _bool(d.lockBlur, lockBlur);
        lockShowMedia = _bool(d.lockShowMedia, lockShowMedia);

        shaderEco = _bool(d.shaderEco, shaderEco);
        shaderSpeed = _num(d.shaderSpeed, shaderSpeed);
        shaderStarIntensity = _num(d.shaderStarIntensity, shaderStarIntensity);
        shaderStarDensity = _num(d.shaderStarDensity, shaderStarDensity);
        shaderPreset = _str(d.shaderPreset, shaderPreset);
        minimapFollow = _bool(d.minimapFollow, minimapFollow);

        weatherEnabled = _bool(d.weatherEnabled, weatherEnabled);
        weatherRefreshMinutes = _num(d.weatherRefreshMinutes, weatherRefreshMinutes);

        if (Array.isArray(d.bookmarks)) {
            const out = [];
            for (let i = 0; i < d.bookmarks.length; i++) {
                const b = d.bookmarks[i];
                if (!b || typeof b !== "object") continue;
                out.push({
                    id: _str(b.id, String(i + 1)),
                    builtin: _str(b.builtin, ""),
                    label: _str(b.label, ""),
                    icon: _str(b.icon, "󰓎"),
                    x: _num(b.x, 0),
                    y: _num(b.y, 0)
                });
            }
            bookmarks = out;
        }
    }

    function payload() {
        return {
            logoGlyph: logoGlyph,
            customHost: customHost,
            uiFont: uiFont,
            monoFont: monoFont,
            cardRadius: cardRadius,
            surfaceOpacity: surfaceOpacity,
            animationsEnabled: animationsEnabled,
            syncMatugen: syncMatugen,
            language: language,
            matugenScheme: matugenScheme,
            matugenMode: matugenMode,
            matugenSource: matugenSource,
            barPosition: barPosition,
            barHeight: barHeight,
            barShowLogo: barShowLogo,
            barShowBookmarks: barShowBookmarks,
            barShowTasks: barShowTasks,
            barShowMedia: barShowMedia,
            barShowCanvas: barShowCanvas,
            barShowTray: barShowTray,
            barShowStatus: barShowStatus,
            barLogoRight: barLogoRight,
            showClockSeconds: showClockSeconds,
            clockFormat: clockFormat,
            launcherWidth: launcherWidth,
            launcherMaxRows: launcherMaxRows,
            launcherShowSubtitles: launcherShowSubtitles,
            notificationsShowHistory: notificationsShowHistory,
            notificationsTimeout: notificationsTimeout,
            lockBlur: lockBlur,
            lockShowMedia: lockShowMedia,
            shaderEco: shaderEco,
            shaderSpeed: shaderSpeed,
            shaderStarIntensity: shaderStarIntensity,
            shaderStarDensity: shaderStarDensity,
            shaderPreset: shaderPreset,
            minimapFollow: minimapFollow,
            weatherEnabled: weatherEnabled,
            weatherRefreshMinutes: weatherRefreshMinutes,
            bookmarks: bookmarks
        };
    }

    function save() {
        _saving = true;
        saveGuard.restart();
        cfgFile.setText(JSON.stringify(payload(), null, 2) + "\n");
    }

    function resetDefaults() {
        logoGlyph = "󰣇";
        customHost = "";
        uiFont = "Inter";
        monoFont = "JetBrainsMono Nerd Font";
        cardRadius = 28;
        surfaceOpacity = 0.94;
        animationsEnabled = true;
        syncMatugen = true;
        language = "auto";
        matugenScheme = "scheme-tonal-spot";
        matugenMode = "dark";
        matugenSource = "";
        barPosition = "top";
        barHeight = 54;
        barShowLogo = true;
        barShowBookmarks = true;
        barShowTasks = true;
        barShowMedia = true;
        barShowCanvas = true;
        barShowTray = true;
        barShowStatus = true;
        barLogoRight = false;
        showClockSeconds = false;
        clockFormat = "HH:mm";
        launcherWidth = 580;
        launcherMaxRows = 7;
        launcherShowSubtitles = true;
        notificationsShowHistory = true;
        notificationsTimeout = 5000;
        lockBlur = true;
        lockShowMedia = true;
        shaderEco = false;
        shaderSpeed = 1.0;
        shaderStarIntensity = 1.0;
        shaderStarDensity = 1.0;
        shaderPreset = "deep-space";
        minimapFollow = true;
        weatherEnabled = true;
        weatherRefreshMinutes = 15;
        bookmarks = [
            { id: "1", builtin: "bmHome",  label: "", icon: "󰋜", x: 0,     y: 0 },
            { id: "2", builtin: "bmCode",  label: "", icon: "󰅩", x: 2400,  y: 0 },
            { id: "3", builtin: "bmWeb",   label: "", icon: "󰖟", x: 0,     y: -1600 },
            { id: "4", builtin: "bmMedia", label: "", icon: "󰎈", x: -2400, y: 0 }
        ];
        save();
    }
}
