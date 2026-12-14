pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import ".."

// MPRIS wrapper with a locally interpolated position so progress bars move
// smoothly even when a player only reports position occasionally.
Singleton {
    id: media

    readonly property var players: Mpris.players ? Mpris.players.values : []
    readonly property var player: {
        const list = players;
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].isPlaying) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool isPlaying: player ? !!player.isPlaying : false
    readonly property string title: player ? (player.trackTitle || "") : ""
    readonly property string artist: player ? (player.trackArtist || "") : ""
    readonly property string album: player ? (player.trackAlbum || "") : ""
    readonly property string artUrl: player ? (player.trackArtUrl || "") : ""
    readonly property string identity: player ? (player.identity || "") : ""
    readonly property real length: player ? (player.length || 0) : 0

    readonly property bool canNext: player ? !!player.canGoNext : false
    readonly property bool canPrev: player ? !!player.canGoPrevious : false
    readonly property bool canToggle: player ? !!player.canTogglePlaying : false

    property int positionRevision: 0
    property real displayPosition: 0
    property real _lastReported: -1

    readonly property real position: {
        media.positionRevision;
        return media.displayPosition;
    }

    readonly property real progress: (length > 0) ? Math.max(0, Math.min(1, position / length)) : 0

    function _resetPosition() {
        const p = player ? (player.position || 0) : 0;
        displayPosition = p;
        _lastReported = p;
        positionRevision++;
    }

    onPlayerChanged: _resetPosition()

    function tick() {
        if (!player) return;
        const p = player.position || 0;
        if (_lastReported < 0 || Math.abs(p - _lastReported) > 0.75) {
            displayPosition = p;
            _lastReported = p;
        } else if (isPlaying) {
            const cap = length > 0 ? length : 86400;
            displayPosition = Math.min(cap, displayPosition + 1);
        }
        positionRevision++;
    }

    function playPause() { if (player && canToggle) player.togglePlaying(); }
    function play() { if (player && player.canPlay) player.play(); }
    function pause() { if (player && player.canPause) player.pause(); }
    function next() { if (player && canNext) player.next(); }
    function previous() { if (player && canPrev) player.previous(); }
    function stop() { if (player && player.canControl) player.stop(); }

    Timer {
        interval: 1000
        repeat: true
        running: media.isPlaying
        onTriggered: media.tick()
    }
}
