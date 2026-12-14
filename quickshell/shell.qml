import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    IpcHandler {
        target: "shell"

        function toggleLauncher(): void { ShellState.toggleLauncher(); }
        function toggleSettings(): void { ShellState.toggleSettings(); }
        function toggleDashboard(): void { ShellState.toggleDashboard(); }
        function toggleMinimap(): void { ShellState.toggleMinimap(); }
        function toggleSwitcher(): void { ShellState.toggleSwitcher(); }
        function togglePower(): void { ShellState.togglePower(); }
        function toggleCheatsheet(): void { ShellState.toggleCheatsheet(); }
        function toggleControl(): void { ShellState.toggleControl(ShellState.focusedScreen); }
        function toggleNotifications(): void { ShellState.toggleNotifications(); }
        function toggleDnd(): void { ShellState.toggleDnd(); }
        function dismissNotifications(): void { ShellState.dismissAllNotifications(); }
        function lock(): void { ShellState.lockScreen(); }
        function unlock(): void { ShellState.lockRequested = false; }
        function closeAll(): void { ShellState.closeAll(); }
        function cycleTheme(): void { Theme.cycleTheme(); }
        function cycleLang(): void { I18n.toggleLang(); }
        function showOsd(): void { ShellState.triggerOsd(); }
        function scanWifi(): void { NetworkService.scan(); }
        function screenshot(): void { DriftService.screenshot(); }
        function refresh(): void {
            DriftService.refresh();
            NetworkService.refresh();
            WeatherService.refresh();
        }
        function saveConfig(): void { Config.save(); }
        function state(): string { return ShellState.debugState(); }
    }

    // Always-on, lightweight surfaces.
    Bar {}
    Osd {}
    PowerMenu {}
    MinimapOverlay {}
    WindowSwitcher {}
    NotificationPopups {}
    NotificationCenter {}
    ClockPopover {}
    MediaPopover {}
    LockScreen {}

    // Heavy overlays are lazy: no QML object tree until first open, then warm.
    Loader {
        active: ShellState.launcherLoaded
        source: "modules/launcher/Launcher.qml"
    }
    Loader {
        active: ShellState.dashboardLoaded
        source: "modules/dashboard/Dashboard.qml"
    }
    Loader {
        active: ShellState.settingsLoaded
        source: "modules/settings/Settings.qml"
    }
    Loader {
        active: ShellState.cheatsheetLoaded
        source: "modules/cheatsheet/Cheatsheet.qml"
    }
}
