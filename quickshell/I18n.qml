pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: i18n

    readonly property string sysLocale: (
        Quickshell.env("LC_ALL") ||
        Quickshell.env("LC_MESSAGES") ||
        Quickshell.env("LANGUAGE") ||
        Quickshell.env("LANG") ||
        "en"
    ).toLowerCase()

    property string lang: sysLocale.startsWith("it") ? "it" : "en"
    readonly property var locale: Qt.locale(lang === "it" ? "it_IT" : "en_US")

    readonly property var dict: ({
        it: {
            bmHome: "Home",
            bmCode: "Code",
            bmWeb: "Web",
            bmMedia: "Media",
            muteShort: "Mute",
            offline: "Offline",
            wifiOff: "Wi-Fi Off",

            netTitle: "Rete",
            mixerTitle: "Mixer",
            muted: "Mutato",
            outputsSub: "Uscite",
            silenceTitle: "Silenzio",
            dndOn: "DND Attivo",
            dndOff: "Notifiche ON",
            themeTitle: "Tema M3",
            appVolumes: "VOLUMI PER APP",
            audioOutputs: "USCITE AUDIO",
            connected: "Connesso",
            netManage: "Gestione rete (nmtui)",
            unknownTrack: "Sconosciuto",

            telemetry: "TELEMETRIA SISTEMA",
            disk: "Disco",
            noPlayback: "Nessuna riproduzione",
            startMediaHint: "Avvia Spotify o un video",
            weekDays: ["L", "M", "M", "G", "V", "S", "D"],
            fitAll: "Fit All",
            actScreenshot: "Screenshot",
            actOcr: "OCR Schermo",
            actPicker: "Color Picker",
            actClipboard: "Clipboard",
            actShader: "Shader Eco",
            actKeybinds: "Keybinds",

            radarTitle: "RADAR CANVAS 2D",
            escClose: "ESC chiude",
            windowsHint: "finestre · Clicca per teletrasportarti",

            searchPlaceholder: "Cerca app…  (= calc · > cmd · @ canvas)",
            calcPrompt: "Digita un'espressione...",
            calcCopyHint: "Invio per copiare il risultato negli appunti",
            calcExample: "Esempio: = (1920 * 2) / 3",
            cmdPrompt: "Digita un comando shell...",
            cmdHint: "Esegui direttamente in background",
            zonePrefix: "Zona",
            teleportSub: "Teletrasporta camera a",
            windowSub: "Finestra",
            noResults: "Nessun risultato trovato",

            lock: "Blocca",
            suspend: "Sospendi",
            logout: "Esci",
            reboot: "Riavvia",
            poweroff: "Spegni",

            csHeader: "SCORCIATOIE DRIFTWM + SHELL",
            csEsc: "Premi ESC per chiudere",
            csGroup1: "SHELL & OVERLAY",
            csGroup2: "CANVAS & FINESTRE",
            csGroup3: "APP & UTILITY",
            kEnter: "Super + Invio",
            kDragL: "Alt + Drag SX",
            kDragR: "Alt + Drag DX",
            csDash: "Dashboard Centrale",
            csMap: "Minimappa 2D Canvas",
            csPower: "Power Menu",
            csHelp: "Questo Cheatsheet",
            csNotif: "Centro Notifiche",
            csTheme: "Cambia Tema M3",
            csReloadWm: "Reload DriftWM",
            csReloadQs: "Riavvia Quickshell",
            csBm: "Salta Bookmark Zona",
            csOrigin: "Origine [0,0] / Zoom 100%",
            csOverview: "Panoramica / Fit Finestra",
            csCenter: "Centra / Fullscreen",
            csPin: "Pin HUD / Sospendi",
            csClose: "Chiudi Finestra",
            csDrag: "Muovi / Cluster",
            csResize: "Ridimensiona",
            csTerm: "Terminale (kitty)",
            csLauncher: "Launcher M3",
            csBrowser: "Zen Browser",
            csFiles: "File Manager (yazi)",
            csEmacs: "Emacs",
            csClip: "Cronologia Clipboard",
            csOcr: "OCR Testo da Schermo",
            csPick: "Color Picker (hex)"
        },
        en: {
            bmHome: "Home",
            bmCode: "Code",
            bmWeb: "Web",
            bmMedia: "Media",
            muteShort: "Mute",
            offline: "Offline",
            wifiOff: "Wi-Fi Off",

            netTitle: "Network",
            mixerTitle: "Mixer",
            muted: "Muted",
            outputsSub: "Outputs",
            silenceTitle: "Silence",
            dndOn: "DND On",
            dndOff: "Alerts On",
            themeTitle: "M3 Theme",
            appVolumes: "APP VOLUMES",
            audioOutputs: "AUDIO OUTPUTS",
            connected: "Connected",
            netManage: "Network manager (nmtui)",
            unknownTrack: "Unknown",

            telemetry: "SYSTEM TELEMETRY",
            disk: "Disk",
            noPlayback: "Nothing playing",
            startMediaHint: "Start Spotify or a video",
            weekDays: ["M", "T", "W", "T", "F", "S", "S"],
            fitAll: "Fit All",
            actScreenshot: "Screenshot",
            actOcr: "Screen OCR",
            actPicker: "Color Picker",
            actClipboard: "Clipboard",
            actShader: "Eco Shader",
            actKeybinds: "Keybinds",

            radarTitle: "2D CANVAS RADAR",
            escClose: "ESC to close",
            windowsHint: "windows · Click to teleport",

            searchPlaceholder: "Search apps…  (= calc · > cmd · @ canvas)",
            calcPrompt: "Type an expression...",
            calcCopyHint: "Enter to copy result to clipboard",
            calcExample: "Example: = (1920 * 2) / 3",
            cmdPrompt: "Type a shell command...",
            cmdHint: "Run directly in background",
            zonePrefix: "Zone",
            teleportSub: "Teleport camera to",
            windowSub: "Window",
            noResults: "No results found",

            lock: "Lock",
            suspend: "Suspend",
            logout: "Log out",
            reboot: "Reboot",
            poweroff: "Power off",

            csHeader: "DRIFTWM + SHELL SHORTCUTS",
            csEsc: "Press ESC to close",
            csGroup1: "SHELL & OVERLAYS",
            csGroup2: "CANVAS & WINDOWS",
            csGroup3: "APPS & UTILITIES",
            kEnter: "Super + Enter",
            kDragL: "Alt + Left Drag",
            kDragR: "Alt + Right Drag",
            csDash: "Central Dashboard",
            csMap: "2D Canvas Minimap",
            csPower: "Power Menu",
            csHelp: "This Cheatsheet",
            csNotif: "Notification Center",
            csTheme: "Switch M3 Theme",
            csReloadWm: "Reload DriftWM",
            csReloadQs: "Restart Quickshell",
            csBm: "Jump to Bookmark Zone",
            csOrigin: "Origin [0,0] / 100% Zoom",
            csOverview: "Overview / Fit Window",
            csCenter: "Center / Fullscreen",
            csPin: "Pin HUD / Suspend",
            csClose: "Close Window",
            csDrag: "Move / Cluster",
            csResize: "Resize",
            csTerm: "Terminal (kitty)",
            csLauncher: "M3 Launcher",
            csBrowser: "Zen Browser",
            csFiles: "File Manager (yazi)",
            csEmacs: "Emacs",
            csClip: "Clipboard History",
            csOcr: "Screen Text OCR",
            csPick: "Color Picker (hex)"
        }
    })

    readonly property var s: dict[lang]

    function toggleLang() {
        lang = (lang === "it") ? "en" : "it";
    }
}
