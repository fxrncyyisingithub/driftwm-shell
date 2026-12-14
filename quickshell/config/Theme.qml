pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

// Material 3 Expressive design tokens.
// Colors come from Matugen when enabled; typography, shape, elevation and
// state-layer tokens are defined here so every module speaks the same language.
Singleton {
    id: theme

    // ── Built-in schemes (fallback when Matugen is unavailable) ─────────────
    readonly property var schemes: [
        {
            name: "Cosmic Violet", icon: "󰏘",
            primary: "#D0BCFF", onPrimary: "#381E72",
            primaryContainer: "#4F378B", onPrimaryContainer: "#EADDFF",
            secondary: "#CCC2DC", onSecondary: "#332D41",
            secondaryContainer: "#4A4458", onSecondaryContainer: "#E8DEF8",
            tertiary: "#EFB8C8", onTertiary: "#492532",
            tertiaryContainer: "#633B48", onTertiaryContainer: "#FFD8E4",
            error: "#F2B8B5", onError: "#601410",
            errorContainer: "#8C1D18", onErrorContainer: "#F9DEDC",
            surface: "#141218", onSurface: "#E6E0E9",
            surfaceVariant: "#49454F", onSurfaceVariant: "#CAC4D0",
            surfaceDim: "#141218", surfaceBright: "#3B383E",
            surfaceLowest: "#0F0D13", surfaceLow: "#1D1B20",
            surfaceContainer: "#211F26", surfaceHigh: "#2B2930", surfaceMax: "#36343B",
            outline: "#938F99", outlineVariant: "#49454F",
            inverseSurface: "#E6E0E9", inverseOnSurface: "#313033", inversePrimary: "#6750A4",
            scrim: "#000000", shadow: "#000000"
        },
        {
            name: "Nebula Rose", icon: "󰄚",
            primary: "#FFB1C8", onPrimary: "#5E1133",
            primaryContainer: "#7B2949", onPrimaryContainer: "#FFD9E2",
            secondary: "#E3BDC6", onSecondary: "#442931",
            secondaryContainer: "#5B3F47", onSecondaryContainer: "#FFD9E2",
            tertiary: "#EFBD94", onTertiary: "#472A0C",
            tertiaryContainer: "#623F20", onTertiaryContainer: "#FFDCC2",
            error: "#FFB4AB", onError: "#690005",
            errorContainer: "#93000A", onErrorContainer: "#FFDAD6",
            surface: "#191114", onSurface: "#F0DEE2",
            surfaceVariant: "#514347", onSurfaceVariant: "#D5C2C6",
            surfaceDim: "#191114", surfaceBright: "#403337",
            surfaceLowest: "#130C0E", surfaceLow: "#22191C",
            surfaceContainer: "#261D20", surfaceHigh: "#31282A", surfaceMax: "#3D3235",
            outline: "#9E8C90", outlineVariant: "#514347",
            inverseSurface: "#F0DEE2", inverseOnSurface: "#382E31", inversePrimary: "#984061",
            scrim: "#000000", shadow: "#000000"
        },
        {
            name: "Emerald Orbit", icon: "󰗇",
            primary: "#A0D49B", onPrimary: "#0A390F",
            primaryContainer: "#235024", onPrimaryContainer: "#BBF0B5",
            secondary: "#B9CCB4", onSecondary: "#243424",
            secondaryContainer: "#3A4B38", onSecondaryContainer: "#D5E8D0",
            tertiary: "#A1CED5", onTertiary: "#00363D",
            tertiaryContainer: "#1F4D53", onTertiaryContainer: "#BCEBF2",
            error: "#FFB4AB", onError: "#690005",
            errorContainer: "#93000A", onErrorContainer: "#FFDAD6",
            surface: "#101510", onSurface: "#E0E4DB",
            surfaceVariant: "#424940", onSurfaceVariant: "#C2C9BD",
            surfaceDim: "#101510", surfaceBright: "#363A34",
            surfaceLowest: "#0B0F0B", surfaceLow: "#181D18",
            surfaceContainer: "#1C211C", surfaceHigh: "#272B26", surfaceMax: "#313631",
            outline: "#8C9389", outlineVariant: "#424940",
            inverseSurface: "#E0E4DB", inverseOnSurface: "#2D322C", inversePrimary: "#3F6B3F",
            scrim: "#000000", shadow: "#000000"
        },
        {
            name: "Deep Indigo", icon: "󰋼",
            primary: "#BAC3FF", onPrimary: "#1D2A6B",
            primaryContainer: "#354283", onPrimaryContainer: "#DEE0FF",
            secondary: "#C3C5DD", onSecondary: "#2C2F42",
            secondaryContainer: "#434659", onSecondaryContainer: "#DFE1F9",
            tertiary: "#E5BAD8", onTertiary: "#45263F",
            tertiaryContainer: "#5C3D55", onTertiaryContainer: "#FFD7F1",
            error: "#FFB4AB", onError: "#690005",
            errorContainer: "#93000A", onErrorContainer: "#FFDAD6",
            surface: "#121318", onSurface: "#E3E1E9",
            surfaceVariant: "#45464F", onSurfaceVariant: "#C5C6D0",
            surfaceDim: "#121318", surfaceBright: "#38393F",
            surfaceLowest: "#0D0E13", surfaceLow: "#1A1B21",
            surfaceContainer: "#1E1F25", surfaceHigh: "#292A2F", surfaceMax: "#34343A",
            outline: "#90909A", outlineVariant: "#45464F",
            inverseSurface: "#E3E1E9", inverseOnSurface: "#2F3036", inversePrimary: "#505CA0",
            scrim: "#000000", shadow: "#000000"
        }
    ]

    property int schemeIndex: 0
    property bool useCustomMatugen: false
    property var customScheme: null

    readonly property var s: (useCustomMatugen && customScheme) ? customScheme : schemes[schemeIndex]
    readonly property var current: s // legacy alias used by the control center
    readonly property string schemeName: s && s.name ? s.name : "Matugen"
    readonly property string schemeIcon: s && s.icon ? s.icon : "󰏘"

    FileView {
        id: matugenFile
        path: Quickshell.env("HOME") + "/.config/quickshell/matugen-colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (parsed && parsed.primary && parsed.surfaceContainer) {
                    theme.customScheme = parsed;
                    if (Config.syncMatugen) theme.useCustomMatugen = true;
                }
            } catch (e) {}
        }
    }

    // ── Color role accessors with safe fallbacks ────────────────────────────
    function role(name, fallback) {
        const v = s ? s[name] : null;
        return (typeof v === "string" && v.length > 0) ? v : fallback;
    }

    readonly property color primary:              role("primary", "#D0BCFF")
    readonly property color onPrimary:            role("onPrimary", "#381E72")
    readonly property color primaryContainer:     role("primaryContainer", "#4F378B")
    readonly property color onPrimaryContainer:   role("onPrimaryContainer", "#EADDFF")

    readonly property color secondary:            role("secondary", "#CCC2DC")
    readonly property color onSecondary:          role("onSecondary", "#332D41")
    readonly property color secondaryContainer:   role("secondaryContainer", "#4A4458")
    readonly property color onSecondaryContainer: role("onSecondaryContainer", "#E8DEF8")

    readonly property color tertiary:             role("tertiary", "#EFB8C8")
    readonly property color onTertiary:           role("onTertiary", "#492532")
    readonly property color tertiaryContainer:    role("tertiaryContainer", "#633B48")
    readonly property color onTertiaryContainer:  role("onTertiaryContainer", "#FFD8E4")

    readonly property color error:                role("error", "#F2B8B5")
    readonly property color onError:              role("onError", "#601410")
    readonly property color errorContainer:       role("errorContainer", "#8C1D18")
    readonly property color onErrorContainer:     role("onErrorContainer", "#F9DEDC")

    readonly property color surface:              role("surface", "#141218")
    readonly property color contentColor:         role("onSurface", "#E6E0E9")
    readonly property color surfaceVariant:       role("surfaceVariant", "#49454F")
    readonly property color contentVariant:       role("onSurfaceVariant", "#CAC4D0")
    readonly property color surfaceDim:           role("surfaceDim", "#141218")
    readonly property color surfaceBright:        role("surfaceBright", "#3B383E")
    readonly property color surfaceLowest:        role("surfaceLowest", "#0F0D13")
    readonly property color outline:              role("outline", "#938F99")
    readonly property color outlineVariant:       role("outlineVariant", "#49454F")
    readonly property color inverseSurface:       role("inverseSurface", "#E6E0E9")
    readonly property color inverseOnSurface:     role("inverseOnSurface", "#313033")
    readonly property color inversePrimary:       role("inversePrimary", "#6750A4")
    readonly property color scrim:                role("scrim", "#000000")
    readonly property color shadow:               role("shadow", "#000000")

    // Alpha-blended surfaces (bar / overlays).
    readonly property color surfaceLow:           withAlpha(role("surfaceLow", "#1D1B20"), Config.surfaceOpacity)
    readonly property color surfaceContainer:     withAlpha(role("surfaceContainer", "#211F26"), 0.95)
    readonly property color surfaceHigh:          withAlpha(role("surfaceHigh", "#2B2930"), 0.96)
    readonly property color surfaceMax:           withAlpha(role("surfaceMax", "#36343B"), 0.98)
    readonly property color bgBase:               withAlpha(role("surface", "#141218"), 0.88)

    // Legacy aliases used by existing panels.
    readonly property color fgOnPrimary:          onPrimary
    readonly property color fgOnPrimaryContainer: onPrimaryContainer
    readonly property color fgOnSecondaryContainer: onSecondaryContainer
    readonly property color fgOnTertiaryContainer:  onTertiaryContainer
    readonly property color fgOnErrorContainer:     onErrorContainer
    readonly property color fgOnSurface:            contentColor
    readonly property color fgOnSurfaceVariant:     contentVariant

    // ── State layers ────────────────────────────────────────────────────────
    readonly property real stateHover: 0.08
    readonly property real stateFocus: 0.10
    readonly property real statePressed: 0.10
    readonly property real stateDragged: 0.16
    readonly property real stateDisabled: 0.38

    readonly property color stateLayer: Qt.rgba(contentColor.r, contentColor.g, contentColor.b, stateHover)
    readonly property color stateLayerPressed: Qt.rgba(contentColor.r, contentColor.g, contentColor.b, statePressed)

    function withAlpha(c, a) {
        const q = Qt.color(c);
        return Qt.rgba(q.r, q.g, q.b, Math.max(0, Math.min(1, a)));
    }

    function mix(a, b, t) {
        const x = Qt.color(a);
        const y = Qt.color(b);
        const k = Math.max(0, Math.min(1, t));
        return Qt.rgba(x.r + (y.r - x.r) * k, x.g + (y.g - x.g) * k, x.b + (y.b - x.b) * k, 1);
    }

    // ── Typography ──────────────────────────────────────────────────────────
    readonly property string uiFont: Config.uiFont
    readonly property string mono: Config.monoFont
    readonly property string font: Config.uiFont // legacy alias

    readonly property var type: ({
        displayLarge:   { size: 57, line: 64, weight: 400, tracking: -0.25 },
        displayMedium:  { size: 45, line: 52, weight: 400, tracking: 0 },
        displaySmall:   { size: 36, line: 44, weight: 400, tracking: 0 },
        headlineLarge:  { size: 32, line: 40, weight: 500, tracking: 0 },
        headlineMedium: { size: 28, line: 36, weight: 500, tracking: 0 },
        headlineSmall:  { size: 24, line: 32, weight: 500, tracking: 0 },
        titleLarge:     { size: 22, line: 28, weight: 500, tracking: 0 },
        titleMedium:    { size: 16, line: 24, weight: 600, tracking: 0.15 },
        titleSmall:     { size: 14, line: 20, weight: 600, tracking: 0.1 },
        bodyLarge:      { size: 16, line: 24, weight: 400, tracking: 0.5 },
        bodyMedium:     { size: 14, line: 20, weight: 400, tracking: 0.25 },
        bodySmall:      { size: 12, line: 16, weight: 400, tracking: 0.4 },
        labelLarge:     { size: 14, line: 20, weight: 600, tracking: 0.1 },
        labelMedium:    { size: 12, line: 16, weight: 600, tracking: 0.5 },
        labelSmall:     { size: 11, line: 16, weight: 600, tracking: 0.5 }
    })

    // ── Shape scale (M3 Expressive) ────────────────────────────────────────
    readonly property int shapeNone: 0
    readonly property int shapeXS: 4
    readonly property int shapeS: 8
    readonly property int shapeM: 12
    readonly property int shapeL: 16
    readonly property int shapeLIncreased: 20
    readonly property int shapeXL: 28
    readonly property int shapeXLIncreased: 32
    readonly property int shapeXXL: 48
    readonly property int shapeFull: 999

    // ── Elevation (opacity of the shadow tint, for MultiEffect) ────────────
    readonly property var elevation: ({
        level0: 0.0, level1: 0.05, level2: 0.08, level3: 0.11, level4: 0.12, level5: 0.14
    })

    // ── Matugen ─────────────────────────────────────────────────────────────
    function syncMatugen(hexColor) {
        if (!Config.syncMatugen) return;
        const script = Quickshell.env("HOME") + "/.config/driftwm/scripts/apply-theme.sh";
        Quickshell.execDetached([script, hexColor || role("primary", "#D0BCFF"), Config.matugenMode || "dark", Config.matugenScheme || "scheme-tonal-spot"]);
    }

    function applySource(source) {
        if (!source) return;
        Config.matugenSource = source;
        const script = Quickshell.env("HOME") + "/.config/driftwm/scripts/apply-theme.sh";
        Quickshell.execDetached([script, source, Config.matugenMode || "dark", Config.matugenScheme || "scheme-tonal-spot"]);
    }

    function setScheme(idx) {
        const n = schemes.length;
        const next = ((idx % n) + n) % n;
        schemeIndex = next;
        useCustomMatugen = false;
        syncMatugen(schemes[next].primary);
    }

    function cycleTheme() {
        setScheme(schemeIndex + 1);
    }
}
