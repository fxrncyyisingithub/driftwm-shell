pragma Singleton
import Quickshell
import QtQuick
import ".."

// Strict IT/EN localisation with automatic system-locale detection.
// Never format dates with Qt.formatDateTime(): use I18n.formatDate/formatTime,
// which route through the active Qt.locale().
Singleton {
    id: i18n

    readonly property string sysLocale: (
        Quickshell.env("LC_ALL") ||
        Quickshell.env("LC_MESSAGES") ||
        Quickshell.env("LANGUAGE") ||
        Quickshell.env("LANG") ||
        "en"
    ).toLowerCase()

    readonly property string systemLang: sysLocale.startsWith("it") ? "it" : "en"
    property string lang: (Config.language === "it" || Config.language === "en") ? Config.language : systemLang
    readonly property var locale: Qt.locale(lang === "it" ? "it_IT" : "en_US")

    Connections {
        target: Config
        function onLanguageChanged() {
            i18n.lang = (Config.language === "it" || Config.language === "en") ? Config.language : i18n.systemLang;
        }
    }

    readonly property var dict: ({
        it: {
            // Generic
            ok: "OK", cancel: "Annulla", close: "Chiudi", save: "Salva", apply: "Applica",
            reset: "Ripristina", add: "Aggiungi", delete: "Elimina", rename: "Rinomina",
            edit: "Modifica", search: "Cerca", loading: "Caricamento", none: "Nessuno",
            unknown: "Sconosciuto", on: "On", off: "Off", enabled: "Attivo", disabled: "Disattivo",
            back: "Indietro", next: "Avanti", previous: "Precedente", done: "Fatto",
            copy: "Copia", copied: "Copiato", error: "Errore", retry: "Riprova",
            refresh: "Aggiorna", all: "Tutto", more: "Altro", less: "Meno",
            yes: "Sì", no: "No", today: "Oggi", tomorrow: "Domani",

            // Bookmarks / zones
            bmHome: "Home", bmCode: "Codice", bmWeb: "Web", bmMedia: "Media",
            muteShort: "Muto", offline: "Offline", wifiOff: "Wi-Fi Off",

            // Network / audio
            netTitle: "Rete", mixerTitle: "Mixer", muted: "Mutato",
            outputsSub: "Uscite", silenceTitle: "Silenzio", dndOn: "DND Attivo",
            dndOff: "Notifiche ON", themeTitle: "Tema M3", appVolumes: "VOLUMI PER APP",
            audioOutputs: "USCITE AUDIO", connected: "Connesso",
            netManage: "Gestione rete (nmtui)", unknownTrack: "Sconosciuto",

            // Telemetry / dashboard
            telemetry: "TELEMETRIA SISTEMA", disk: "Disco",
            noPlayback: "Nessuna riproduzione", startMediaHint: "Avvia Spotify o un video",
            weekDays: ["L", "M", "M", "G", "V", "S", "D"],
            fitAll: "Fit All", actScreenshot: "Screenshot", actOcr: "OCR Schermo",
            actPicker: "Color Picker", actClipboard: "Clipboard", actShader: "Shader Eco",
            actKeybinds: "Keybinds",

            // Canvas
            radarTitle: "RADAR CANVAS 2D", escClose: "ESC chiude",
            windowsHint: "finestre · Clicca per teletrasportarti",
            canvasTitle: "Canvas", canvasPos: "Posizione canvas", offscreen: "Fuori schermo",
            currentWindow: "Finestra attiva", jumpToWindow: "Vai alla finestra",
            switcherTitle: "FINESTRE SUL CANVAS",

            // Launcher
            searchPlaceholder: "Cerca app…  (= calc · > cmd · @ canvas)",
            calcPrompt: "Digita un'espressione...",
            calcCopyHint: "Invio per copiare il risultato negli appunti",
            calcExample: "Esempio: = (1920 * 2) / 3",
            cmdPrompt: "Digita un comando shell...",
            cmdHint: "Esegui direttamente in background",
            zonePrefix: "Zona", teleportSub: "Teletrasporta camera a",
            windowSub: "Finestra", noResults: "Nessun risultato trovato",

            // Power
            powerTitle: "Alimentazione", lock: "Blocca", suspend: "Sospendi",
            logout: "Esci", reboot: "Riavvia", poweroff: "Spegni",
            confirmLogout: "Uscire dalla sessione?", confirmReboot: "Riavviare il sistema?",
            confirmPoweroff: "Spegnere il sistema?",

            // Cheatsheet
            csHeader: "SCORCIATOIE DRIFTWM + SHELL", csEsc: "Premi ESC per chiudere",
            csGroup1: "SHELL & OVERLAY", csGroup2: "CANVAS & FINESTRE",
            csGroup3: "APP & UTILITY",
            kEnter: "Super + Invio", kDragL: "Alt + Drag SX", kDragR: "Alt + Drag DX",
            csDash: "Dashboard Centrale", csMap: "Minimappa 2D Canvas",
            csPower: "Power Menu", csHelp: "Questo Cheatsheet",
            csNotif: "Centro Notifiche", csTheme: "Cambia Tema M3",
            csReloadWm: "Reload DriftWM", csReloadQs: "Riavvia Quickshell",
            csBm: "Salta Bookmark Zona", csOrigin: "Origine [0,0] / Zoom 100%",
            csOverview: "Panoramica / Fit Finestra", csCenter: "Centra / Fullscreen",
            csPin: "Pin HUD / Sospendi", csClose: "Chiudi Finestra",
            csDrag: "Muovi / Cluster", csResize: "Ridimensiona",
            csTerm: "Terminale (kitty)", csLauncher: "Launcher M3",
            csBrowser: "Zen Browser", csFiles: "File Manager (yazi)",
            csEmacs: "Emacs", csClip: "Cronologia Clipboard",
            csOcr: "OCR Testo da Schermo", csPick: "Color Picker (hex)",
            csSwitcher: "Switcher Finestre", csLock: "Blocca Schermo",
            csSettings: "Impostazioni Shell", csZoom: "Zoom Canvas",
            csPan: "Pan Camera", csCanvasMinimap: "Minimappa Canvas",

            // Settings
            settingsTitle: "Impostazioni", appearance: "Aspetto", matugenSec: "Matugen",
            barSec: "Barra", launcherSec: "Launcher", canvasSec: "Canvas & Shader",
            systemSec: "Sistema & Scorciatoie", about: "Informazioni",
            schemeType: "Tipo di schema", palette: "Palette", customColor: "Colore personalizzato",
            wallpaper: "Sfondo", pickColor: "Scegli colore", applyTheme: "Applica tema",
            surfaceOpacity: "Opacità superfici", cornerRadius: "Raggio angoli",
            animations: "Animazioni", syncMatugen: "Sincronizza Matugen",
            uiFontLabel: "Font interfaccia", monoFontLabel: "Font mono",
            barPosition: "Posizione barra", positionTop: "In alto", positionBottom: "In basso",
            showLogo: "Mostra logo", logoGlyph: "Glifo logo", customGlyph: "Glifo personalizzato",
            hostTitle: "Titolo host", modules: "Moduli", clockFormat: "Formato orologio",
            showSeconds: "Mostra secondi", visibleRows: "Righe visibili",
            showSubtitles: "Mostra sottotitoli", width: "Larghezza",
            shaderStudio: "Shader Studio", shaderPreset: "Preset shader", ecoMode: "Modalità Eco",
            animationSpeed: "Velocità animazione", starIntensity: "Intensità stelle",
            starDensity: "Densità stelle", restoreShader: "Ripristina shader",
            bookmarksTitle: "Bookmark canvas", addBookmark: "Aggiungi bookmark",
            renameBookmark: "Rinomina bookmark", deleteBookmark: "Elimina bookmark",
            saveCurrentView: "Salva vista corrente", bookmarkName: "Nome",
            bookmarkX: "X", bookmarkY: "Y", noBookmarks: "Nessun bookmark",
            languageLabel: "Lingua", keybinds: "Scorciatoie", resetDefaults: "Ripristina default",
            resetConfirm: "Ripristinare tutte le impostazioni?", version: "Versione",
            aboutText: "Shell Material 3 Expressive per driftwm.", gestures: "Gesti",

            // Notifications
            notificationsTitle: "Notifiche", noNotifications: "Nessuna notifica",
            clearAll: "Cancella tutte", clear: "Cancella", dnd: "Non disturbare",
            history: "Cronologia", markAllRead: "Segna tutte come lette",
            emptyHistory: "Cronologia vuota", appNotifications: "Notifiche app",
            actions: "Azioni", notificationCenter: "Centro notifiche",

            // Lockscreen
            lockTitle: "Bloccato", unlock: "Sblocca", password: "Password",
            enterPassword: "Inserisci la password", wrongPassword: "Password errata",
            authenticating: "Autenticazione…", locked: "Sessione bloccata",
            capsLock: "Blocco maiuscole attivo", user: "Utente", session: "Sessione",

            // OSD
            volumeLabel: "Volume", micLabel: "Microfono", micMuted: "Microfono muto",
            capsOn: "Maiuscole attive", zoomLabel: "Zoom canvas", brightnessLabel: "Luminosità",

            // Popovers
            quickMixer: "Mixer rapido", outputsTitle: "Uscite audio",
            wifiNetworks: "Reti Wi-Fi", scanning: "Scansione…", noNetworks: "Nessuna rete",
            connect: "Connetti", disconnect: "Disconnetti", signalStrength: "Segnale",
            secured: "Protetta", openNetwork: "Aperta", forget: "Dimentica",

            // Weather
            weatherTitle: "Meteo", feelsLike: "Percepita", humidity: "Umidità",
            wind: "Vento", uvIndex: "Indice UV", visibility: "Visibilità",
            sunrise: "Alba", sunset: "Tramonto", updated: "Aggiornato",
            unavailable: "Non disponibile", weatherError: "Meteo non disponibile",
            wClear: "Sereno", wPartly: "Parzialmente nuvoloso", wCloudy: "Nuvoloso",
            wOvercast: "Coperto", wMist: "Foschia", wRain: "Pioggia",
            wDrizzle: "Pioggerella", wSnow: "Neve", wThunder: "Temporale", wFog: "Nebbia",

            // Dates
            dateShort: "dd MMM", dateLong: "dddd d MMMM", monthYear: "MMMM yyyy"
        },

        en: {
            // Generic
            ok: "OK", cancel: "Cancel", close: "Close", save: "Save", apply: "Apply",
            reset: "Reset", add: "Add", delete: "Delete", rename: "Rename",
            edit: "Edit", search: "Search", loading: "Loading", none: "None",
            unknown: "Unknown", on: "On", off: "Off", enabled: "Enabled", disabled: "Disabled",
            back: "Back", next: "Next", previous: "Previous", done: "Done",
            copy: "Copy", copied: "Copied", error: "Error", retry: "Retry",
            refresh: "Refresh", all: "All", more: "More", less: "Less",
            yes: "Yes", no: "No", today: "Today", tomorrow: "Tomorrow",

            // Bookmarks / zones
            bmHome: "Home", bmCode: "Code", bmWeb: "Web", bmMedia: "Media",
            muteShort: "Mute", offline: "Offline", wifiOff: "Wi-Fi Off",

            // Network / audio
            netTitle: "Network", mixerTitle: "Mixer", muted: "Muted",
            outputsSub: "Outputs", silenceTitle: "Silence", dndOn: "DND On",
            dndOff: "Alerts On", themeTitle: "M3 Theme", appVolumes: "APP VOLUMES",
            audioOutputs: "AUDIO OUTPUTS", connected: "Connected",
            netManage: "Network manager (nmtui)", unknownTrack: "Unknown",

            // Telemetry / dashboard
            telemetry: "SYSTEM TELEMETRY", disk: "Disk",
            noPlayback: "Nothing playing", startMediaHint: "Start Spotify or a video",
            weekDays: ["M", "T", "W", "T", "F", "S", "S"],
            fitAll: "Fit All", actScreenshot: "Screenshot", actOcr: "Screen OCR",
            actPicker: "Color Picker", actClipboard: "Clipboard", actShader: "Eco Shader",
            actKeybinds: "Keybinds",

            // Canvas
            radarTitle: "2D CANVAS RADAR", escClose: "ESC to close",
            windowsHint: "windows · Click to teleport",
            canvasTitle: "Canvas", canvasPos: "Canvas position", offscreen: "Off-screen",
            currentWindow: "Focused window", jumpToWindow: "Jump to window",
            switcherTitle: "WINDOWS ON THE CANVAS",

            // Launcher
            searchPlaceholder: "Search apps…  (= calc · > cmd · @ canvas)",
            calcPrompt: "Type an expression...",
            calcCopyHint: "Enter to copy result to clipboard",
            calcExample: "Example: = (1920 * 2) / 3",
            cmdPrompt: "Type a shell command...",
            cmdHint: "Run directly in background",
            zonePrefix: "Zone", teleportSub: "Teleport camera to",
            windowSub: "Window", noResults: "No results found",

            // Power
            powerTitle: "Power", lock: "Lock", suspend: "Suspend",
            logout: "Log out", reboot: "Reboot", poweroff: "Power off",
            confirmLogout: "Log out of the session?", confirmReboot: "Reboot the system?",
            confirmPoweroff: "Power off the system?",

            // Cheatsheet
            csHeader: "DRIFTWM + SHELL SHORTCUTS", csEsc: "Press ESC to close",
            csGroup1: "SHELL & OVERLAYS", csGroup2: "CANVAS & WINDOWS",
            csGroup3: "APPS & UTILITIES",
            kEnter: "Super + Enter", kDragL: "Alt + Left Drag", kDragR: "Alt + Right Drag",
            csDash: "Central Dashboard", csMap: "2D Canvas Minimap",
            csPower: "Power Menu", csHelp: "This Cheatsheet",
            csNotif: "Notification Center", csTheme: "Switch M3 Theme",
            csReloadWm: "Reload DriftWM", csReloadQs: "Restart Quickshell",
            csBm: "Jump to Bookmark Zone", csOrigin: "Origin [0,0] / 100% Zoom",
            csOverview: "Overview / Fit Window", csCenter: "Center / Fullscreen",
            csPin: "Pin HUD / Suspend", csClose: "Close Window",
            csDrag: "Move / Cluster", csResize: "Resize",
            csTerm: "Terminal (kitty)", csLauncher: "M3 Launcher",
            csBrowser: "Zen Browser", csFiles: "File Manager (yazi)",
            csEmacs: "Emacs", csClip: "Clipboard History",
            csOcr: "Screen Text OCR", csPick: "Color Picker (hex)",
            csSwitcher: "Window Switcher", csLock: "Lock Screen",
            csSettings: "Shell Settings", csZoom: "Canvas Zoom",
            csPan: "Pan Camera", csCanvasMinimap: "Canvas Minimap",

            // Settings
            settingsTitle: "Settings", appearance: "Appearance", matugenSec: "Matugen",
            barSec: "Bar", launcherSec: "Launcher", canvasSec: "Canvas & Shader",
            systemSec: "System & Shortcuts", about: "About",
            schemeType: "Scheme type", palette: "Palette", customColor: "Custom color",
            wallpaper: "Wallpaper", pickColor: "Pick color", applyTheme: "Apply theme",
            surfaceOpacity: "Surface opacity", cornerRadius: "Corner radius",
            animations: "Animations", syncMatugen: "Sync Matugen",
            uiFontLabel: "UI font", monoFontLabel: "Mono font",
            barPosition: "Bar position", positionTop: "Top", positionBottom: "Bottom",
            showLogo: "Show logo", logoGlyph: "Logo glyph", customGlyph: "Custom glyph",
            hostTitle: "Host title", modules: "Modules", clockFormat: "Clock format",
            showSeconds: "Show seconds", visibleRows: "Visible rows",
            showSubtitles: "Show subtitles", width: "Width",
            shaderStudio: "Shader Studio", shaderPreset: "Shader preset", ecoMode: "Eco mode",
            animationSpeed: "Animation speed", starIntensity: "Star intensity",
            starDensity: "Star density", restoreShader: "Restore shader",
            bookmarksTitle: "Canvas bookmarks", addBookmark: "Add bookmark",
            renameBookmark: "Rename bookmark", deleteBookmark: "Delete bookmark",
            saveCurrentView: "Save current view", bookmarkName: "Name",
            bookmarkX: "X", bookmarkY: "Y", noBookmarks: "No bookmarks",
            languageLabel: "Language", keybinds: "Keybinds", resetDefaults: "Reset defaults",
            resetConfirm: "Reset every setting?", version: "Version",
            aboutText: "Material 3 Expressive shell for driftwm.", gestures: "Gestures",

            // Notifications
            notificationsTitle: "Notifications", noNotifications: "No notifications",
            clearAll: "Clear all", clear: "Clear", dnd: "Do not disturb",
            history: "History", markAllRead: "Mark all as read",
            emptyHistory: "History is empty", appNotifications: "App notifications",
            actions: "Actions", notificationCenter: "Notification center",

            // Lockscreen
            lockTitle: "Locked", unlock: "Unlock", password: "Password",
            enterPassword: "Enter password", wrongPassword: "Wrong password",
            authenticating: "Authenticating…", locked: "Session locked",
            capsLock: "Caps Lock is on", user: "User", session: "Session",

            // OSD
            volumeLabel: "Volume", micLabel: "Microphone", micMuted: "Microphone muted",
            capsOn: "Caps Lock on", zoomLabel: "Canvas zoom", brightnessLabel: "Brightness",

            // Popovers
            quickMixer: "Quick mixer", outputsTitle: "Audio outputs",
            wifiNetworks: "Wi-Fi networks", scanning: "Scanning…", noNetworks: "No networks",
            connect: "Connect", disconnect: "Disconnect", signalStrength: "Signal",
            secured: "Secured", openNetwork: "Open", forget: "Forget",

            // Weather
            weatherTitle: "Weather", feelsLike: "Feels like", humidity: "Humidity",
            wind: "Wind", uvIndex: "UV index", visibility: "Visibility",
            sunrise: "Sunrise", sunset: "Sunset", updated: "Updated",
            unavailable: "Unavailable", weatherError: "Weather unavailable",
            wClear: "Clear", wPartly: "Partly cloudy", wCloudy: "Cloudy",
            wOvercast: "Overcast", wMist: "Mist", wRain: "Rain",
            wDrizzle: "Drizzle", wSnow: "Snow", wThunder: "Thunderstorm", wFog: "Fog",

            // Dates
            dateShort: "dd MMM", dateLong: "dddd d MMMM", monthYear: "MMMM yyyy"
        }
    })

    readonly property var s: dict[lang]

    function setLang(code) {
        const v = (code === "it" || code === "en") ? code : "auto";
        Config.language = v;
        lang = (v === "auto") ? systemLang : v;
    }

    function toggleLang() {
        setLang(lang === "it" ? "en" : "it");
    }

    // Locale-aware formatting helpers. Always prefer these over Qt.formatDateTime.
    function formatDate(date, fmt) {
        return locale.toString(date, fmt || s.dateShort);
    }

    function formatTime(date, fmt) {
        return locale.toString(date, fmt || Config.clockFormat || "HH:mm");
    }

    function formatNumber(n, decimals) {
        return locale.toString(Number(n), "f", decimals === undefined ? 0 : decimals);
    }
}
