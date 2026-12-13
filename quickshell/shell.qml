import Quickshell
import Quickshell.Io
import QtQuick
import "."

ShellRoot {
    IpcHandler {
        target: "shell"
        function toggleLauncher(): void { ShellState.toggleLauncher(); }
        function toggleDashboard(): void { ShellState.toggleDashboard(); }
        function toggleMinimap(): void { ShellState.toggleMinimap(); }
        function togglePower(): void { ShellState.togglePower(); }
        function toggleCheatsheet(): void { ShellState.toggleCheatsheet(); }
        function toggleControl(): void { ShellState.toggleControl(ShellState.focusedScreen); }
        function cycleTheme(): void { Theme.cycleTheme(); }
        function cycleLang(): void { I18n.toggleLang(); }
        function showOsd(): void { ShellState.triggerOsd(); }
    }

    Bar {}
    Launcher {}
    Dashboard {}
    MinimapOverlay {}
    PowerMenu {}
    Cheatsheet {}
    Osd {}
}
