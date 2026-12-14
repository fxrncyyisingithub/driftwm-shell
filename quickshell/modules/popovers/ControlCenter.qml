import Quickshell
import QtQuick
import QtQuick.Layouts
import "../.."

PopupWindow {
    id: controlPopup
    required property var anchorBar
    required property var monitorData

    property bool shouldShow: ShellState.controlOpen && (ShellState.controlScreen === monitorData)

    anchor.window: anchorBar
    anchor.rect.x: Math.max(10, anchorBar.width - implicitWidth - 10)
    anchor.rect.y: anchorBar.height + 2
    visible: shouldShow || popupCard.animProgress > 0.01
    implicitWidth: 396
    implicitHeight: popupCol.implicitHeight + 52
    color: "transparent"

    Rectangle {
        id: popupCard
        property real animProgress: controlPopup.shouldShow ? 1.0 : 0.0

        Behavior on animProgress { enabled: Config.animationsEnabled;
            NumberAnimation {
                duration: controlPopup.shouldShow ? 280 : 170
                easing.type: controlPopup.shouldShow ? Easing.OutExpo : Easing.InCubic
            }
        }

        x: 4
        y: 4 + (1.0 - animProgress) * -14
        width: parent.width - 8
        height: popupCol.implicitHeight + 36
        radius: 28
        color: Theme.surfaceLow
        border.width: 1
        border.color: Theme.outlineVariant
        opacity: animProgress
        scale: 0.92 + (0.08 * animProgress)
        transformOrigin: Item.TopRight

        ColumnLayout {
            id: popupCol
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 18
            spacing: 12

            // 1. HEADER
            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true
                    Text {
                        text: I18n.formatTime(ShellState.now, Config.clockFormat)
                        color: Theme.fgOnSurface
                        font.family: Theme.font
                        font.pixelSize: 20
                        font.bold: true
                    }
                    Text {
                        text: ShellState.netIp !== "" ? `${ShellState.netIp} · ${ShellState.kbLayout.toUpperCase()}` : `${I18n.s.offline} · ${ShellState.kbLayout.toUpperCase()}`
                        color: Theme.fgOnSurfaceVariant
                        font.family: Theme.font
                        font.pixelSize: 10
                    }
                }

                // Apri Dashboard
                Rectangle {
                    implicitWidth: 36; implicitHeight: 36; radius: 18
                    color: dashBtn.containsMouse ? Theme.primaryContainer : Theme.surfaceHigh
                    scale: dashBtn.pressed ? 0.88 : 1.0
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 6.0; damping: 0.35 } }
                    Text { anchors.centerIn: parent; text: "󰕮"; color: Theme.primary; font.family: Theme.font; font.pixelSize: 15 }
                    MouseArea {
                        id: dashBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.toggleDashboard()
                    }
                }

                // Power Menu
                Rectangle {
                    implicitWidth: 36; implicitHeight: 36; radius: 18
                    color: pwrBtn.containsMouse ? Theme.errorContainer : Theme.surfaceHigh
                    scale: pwrBtn.pressed ? 0.88 : 1.0
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 6.0; damping: 0.35 } }
                    Text { anchors.centerIn: parent; text: "󰐥"; color: pwrBtn.containsMouse ? Theme.fgOnErrorContainer : Theme.error; font.family: Theme.font; font.pixelSize: 15 }
                    MouseArea {
                        id: pwrBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.togglePower()
                    }
                }
            }

            // 2. GRIGLIA 2x2 QUICK SETTINGS TILES
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                // TILE WI-FI
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 60
                    radius: ShellState.wifiEnabled ? 28 : 16
                    color: ShellState.wifiEnabled ? Theme.primaryContainer : Theme.surfaceHigh
                    scale: wtM.pressed ? 0.94 : 1.0
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutBack } }
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(180) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                        Text {
                            text: ShellState.netType === "wifi" ? "󰖩" : (ShellState.netType === "ethernet" ? "󰈀" : "󰤭")
                            color: ShellState.wifiEnabled ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant
                            font.family: Theme.font; font.pixelSize: 18
                        }
                        ColumnLayout {
                            spacing: 1; Layout.fillWidth: true
                            Text { text: I18n.s.netTitle; color: ShellState.wifiEnabled ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; font.bold: true }
                            Text { text: ShellState.netName; color: ShellState.wifiEnabled ? Theme.primary : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                        }
                        Text {
                            text: "󰅀"
                            rotation: ShellState.expandedDrawer === "wifi" ? 180 : 0
                            Behavior on rotation { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutBack } }
                            color: ShellState.wifiEnabled ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant
                            font.family: Theme.font; font.pixelSize: 14
                        }
                    }

                    MouseArea {
                        id: wtM; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                const next = !ShellState.wifiEnabled;
                                ShellState.wifiEnabled = next;
                                Quickshell.execDetached(["nmcli", "radio", "wifi", next ? "on" : "off"]);
                            } else {
                                ShellState.expandedDrawer = (ShellState.expandedDrawer === "wifi") ? "" : "wifi";
                                if (ShellState.expandedDrawer === "wifi") ShellState.refreshSlow();
                            }
                        }
                    }
                }

                // TILE AUDIO & MIXER PER-APP
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 60
                    radius: !ShellState.isMuted ? 28 : 16
                    color: !ShellState.isMuted ? Theme.secondaryContainer : Theme.errorContainer
                    scale: atM.pressed ? 0.94 : 1.0
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutBack } }
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(180) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                        Text {
                            text: ShellState.isMuted ? "󰖁" : "󰕾"
                            color: !ShellState.isMuted ? Theme.fgOnSecondaryContainer : Theme.fgOnErrorContainer
                            font.family: Theme.font; font.pixelSize: 18
                        }
                        ColumnLayout {
                            spacing: 1; Layout.fillWidth: true
                            Text { text: I18n.s.mixerTitle; color: !ShellState.isMuted ? Theme.fgOnSecondaryContainer : Theme.fgOnErrorContainer; font.family: Theme.font; font.pixelSize: 12; font.bold: true }
                            Text { text: ShellState.isMuted ? I18n.s.muted : `${ShellState.audioStreams.length} app · ${ShellState.volPct}%`; color: !ShellState.isMuted ? Theme.secondary : Theme.error; font.family: Theme.font; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                        }
                        Text {
                            text: "󰅀"
                            rotation: ShellState.expandedDrawer === "audio" ? 180 : 0
                            Behavior on rotation { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutBack } }
                            color: !ShellState.isMuted ? Theme.fgOnSecondaryContainer : Theme.fgOnErrorContainer
                            font.family: Theme.font; font.pixelSize: 14
                        }
                    }

                    MouseArea {
                        id: atM; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) ShellState.toggleMute();
                            else {
                                ShellState.expandedDrawer = (ShellState.expandedDrawer === "audio") ? "" : "audio";
                                ShellState.refreshSlow();
                            }
                        }
                    }
                }

                // TILE DND
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 60
                    radius: ShellState.dndEnabled ? 28 : 16
                    color: ShellState.dndEnabled ? Theme.tertiaryContainer : Theme.surfaceHigh
                    scale: dndM.pressed ? 0.94 : 1.0
                    Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(220); easing.type: Easing.OutBack } }
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(180) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                        Text { text: ShellState.dndEnabled ? "󰂛" : "󰂚"; color: ShellState.dndEnabled ? Theme.fgOnTertiaryContainer : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 18 }
                        ColumnLayout {
                            spacing: 1; Layout.fillWidth: true
                            Text { text: I18n.s.silenceTitle; color: ShellState.dndEnabled ? Theme.fgOnTertiaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; font.bold: true }
                            Text { text: ShellState.dndEnabled ? I18n.s.dndOn : I18n.s.dndOff; color: ShellState.dndEnabled ? Theme.tertiary : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10 }
                        }
                    }

                    MouseArea {
                        id: dndM; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            ShellState.dndEnabled = !ShellState.dndEnabled;
                            ShellState.toggleDnd();
                        }
                    }
                }

                // TILE TEMA LIVE
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 60
                    radius: 16
                    color: thM.containsMouse ? Theme.surfaceMax : Theme.surfaceHigh
                    scale: thM.pressed ? 0.94 : 1.0
                    Behavior on color { enabled: Config.animationsEnabled; ColorAnimation { duration: Motion.dur(160) } }
                    Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 5.5; damping: 0.35 } }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                        Text { text: Theme.schemeIcon; color: Theme.primary; font.family: Theme.font; font.pixelSize: 18 }
                        ColumnLayout {
                            spacing: 1; Layout.fillWidth: true
                            Text { text: I18n.s.themeTitle; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; font.bold: true }
                            Text { text: Theme.schemeName; color: Theme.primary; font.family: Theme.font; font.pixelSize: 10 }
                        }
                    }

                    MouseArea {
                        id: thM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.cycleTheme()
                    }
                }
            }

            // 3. M3 EXPRESSIVE SPLIT-TRACK MASTER VOLUME SLIDER
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 54; radius: 20
                color: Theme.surfaceHigh

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12

                    Rectangle {
                        implicitWidth: 32; implicitHeight: 32; radius: 16
                        color: ShellState.isMuted ? Theme.errorContainer : Theme.primaryContainer
                        scale: mqM.pressed ? 0.86 : 1.0
                        Behavior on scale { enabled: Config.animationsEnabled; SpringAnimation { spring: 6.0; damping: 0.35 } }
                        Text {
                            anchors.centerIn: parent
                            text: ShellState.isMuted ? "󰖁" : (ShellState.volPct < 35 ? "󰕿" : (ShellState.volPct < 70 ? "󰖀" : "󰕾"))
                            color: ShellState.isMuted ? Theme.fgOnErrorContainer : Theme.fgOnPrimaryContainer
                            font.family: Theme.font; font.pixelSize: 15
                        }
                        MouseArea { id: mqM; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggleMute() }
                    }

                    Item {
                        id: sliderArea
                        Layout.fillWidth: true; implicitHeight: 30
                        property real ratio: Math.max(0, Math.min(1, ShellState.volPct / 150.0))
                        Behavior on ratio { enabled: Config.animationsEnabled; NumberAnimation { duration: sliderM.pressed ? 40 : 150; easing.type: Easing.OutCubic } }
                        property real handleX: ratio * Math.max(0, width - 6)

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: 0; width: Math.max(0, sliderArea.handleX - 5); height: 14; radius: 7
                            color: ShellState.isMuted ? Theme.error : (ShellState.volPct > 100 ? Theme.tertiary : Theme.primary)
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: sliderArea.handleX + 11; width: Math.max(0, sliderArea.width - (sliderArea.handleX + 11)); height: 14; radius: 7
                            color: Theme.surfaceMax
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: sliderArea.handleX + (6 - width) / 2
                            width: sliderM.pressed ? 4 : 6; height: sliderM.pressed ? 30 : 24; radius: width / 2
                            color: ShellState.isMuted ? Theme.error : Theme.primary
                            Behavior on width { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(110) } }
                            Behavior on height { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(160); easing.type: Easing.OutBack } }
                        }

                        MouseArea {
                            id: sliderM; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onPressed: (mouse) => ShellState.setVolume((mouse.x / width) * 150)
                            onPositionChanged: (mouse) => { if (pressed) ShellState.setVolume((mouse.x / width) * 150); }
                        }
                    }

                    Text {
                        text: `${ShellState.volPct}%`
                        color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                        Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight
                    }
                }
            }

            // 4. DRAWER AUDIO: MIXER PER-APP + DISPOSITIVI DI USCITA
            Rectangle {
                property bool isOpen: ShellState.expandedDrawer === "audio"
                visible: isOpen || implicitHeight > 0.5
                Layout.fillWidth: true
                implicitHeight: isOpen ? (audioCol.implicitHeight + 20) : 0
                opacity: isOpen ? 1.0 : 0.0
                clip: true; radius: 20; color: Theme.surfaceHigh
                Behavior on implicitHeight { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(280); easing.type: Easing.OutExpo } }
                Behavior on opacity { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180) } }

                ColumnLayout {
                    id: audioCol
                    anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                    spacing: 6

                    Text {
                        visible: ShellState.audioStreams.length > 0
                        text: I18n.s.appVolumes
                        color: Theme.primary; font.family: Theme.font; font.pixelSize: 9; font.bold: true
                        Layout.leftMargin: 4
                    }

                    Repeater {
                        model: ShellState.audioStreams
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; implicitHeight: 42; radius: 14
                            color: Theme.surfaceContainer

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8

                                Text {
                                    text: modelData.muted ? "󰖁" : "󰎆"
                                    color: modelData.muted ? Theme.error : Theme.tertiary
                                    font.family: Theme.font; font.pixelSize: 13
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggleStreamMute(modelData.id) }
                                }
                                Text {
                                    text: modelData.name
                                    color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                    elide: Text.ElideRight; Layout.preferredWidth: 96
                                }
                                Item {
                                    Layout.fillWidth: true; implicitHeight: 20
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width; height: 8; radius: 4; color: Theme.surfaceMax
                                        Rectangle {
                                            width: Math.min(parent.width, parent.width * (modelData.vol / 150.0))
                                            height: parent.height; radius: 4
                                            color: modelData.muted ? Theme.error : Theme.tertiary
                                        }
                                    }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onPressed: (m) => ShellState.setStreamVolume(modelData.id, (m.x / width) * 150)
                                        onPositionChanged: (m) => { if (pressed) ShellState.setStreamVolume(modelData.id, (m.x / width) * 150); }
                                    }
                                }
                                Text {
                                    text: `${modelData.vol}%`
                                    color: Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10
                                    Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight
                                }
                            }
                        }
                    }

                    Text {
                        text: I18n.s.audioOutputs
                        color: Theme.primary; font.family: Theme.font; font.pixelSize: 9; font.bold: true
                        Layout.leftMargin: 4; Layout.topMargin: ShellState.audioStreams.length > 0 ? 4 : 0
                    }

                    Repeater {
                        model: ShellState.audioSinks
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; implicitHeight: 32; radius: 16
                            color: modelData.active ? Theme.primaryContainer : (sH.containsMouse ? Theme.surfaceMax : "transparent")
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                                Text { text: modelData.active ? "󰄬" : "󰓃"; color: modelData.active ? Theme.fgOnPrimaryContainer : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 12 }
                                Text { text: modelData.desc; color: modelData.active ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: modelData.active; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            MouseArea {
                                id: sH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["pactl", "set-default-sink", modelData.name]);
                                    ShellState.refreshSlow();
                                }
                            }
                        }
                    }
                }
            }

            // 5. DRAWER WI-FI
            Rectangle {
                property bool isOpen: ShellState.expandedDrawer === "wifi"
                visible: isOpen || implicitHeight > 0.5
                Layout.fillWidth: true
                implicitHeight: isOpen ? (wifiCol.implicitHeight + 20) : 0
                opacity: isOpen ? 1.0 : 0.0
                clip: true; radius: 20; color: Theme.surfaceHigh
                Behavior on implicitHeight { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(280); easing.type: Easing.OutExpo } }
                Behavior on opacity { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180) } }

                ColumnLayout {
                    id: wifiCol
                    anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                    spacing: 6

                    Repeater {
                        model: ShellState.wifiEnabled ? ShellState.wifiList : []
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true; implicitHeight: 32; radius: 16
                            color: modelData.active ? Theme.primaryContainer : (nH.containsMouse ? Theme.surfaceMax : "transparent")
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                                Text { text: modelData.signal > 70 ? "󰤨" : (modelData.signal > 45 ? "󰤥" : "󰤢"); color: modelData.active ? Theme.fgOnPrimaryContainer : Theme.primary; font.family: Theme.font; font.pixelSize: 13 }
                                Text { text: modelData.ssid; color: modelData.active ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: modelData.active; elide: Text.ElideRight; Layout.fillWidth: true }
                                Text { text: modelData.active ? I18n.s.connected : (modelData.sec !== "" ? "󰌾" : ""); color: modelData.active ? Theme.primary : Theme.fgOnSurfaceVariant; font.family: Theme.font; font.pixelSize: 10 }
                            }
                            MouseArea {
                                id: nH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    ShellState.closeAll();
                                    Quickshell.execDetached(["sh", "-c", `nmcli dev wifi connect "${modelData.ssid}" || kitty -e nmtui`]);
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true; implicitHeight: 32; radius: 16
                        color: nmM.containsMouse ? Theme.primary : Theme.secondaryContainer
                        Text { anchors.centerIn: parent; text: "󰛳  " + I18n.s.netManage; color: nmM.containsMouse ? Theme.fgOnPrimary : Theme.fgOnSecondaryContainer; font.family: Theme.font; font.pixelSize: 11; font.bold: true }
                        MouseArea {
                            id: nmM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { ShellState.closeAll(); Quickshell.execDetached(["kitty", "-e", "nmtui"]); }
                        }
                    }
                }
            }

            // 6. NATIVE MPRIS MEDIA CARD (Con Copertina Reale)
            Rectangle {
                visible: ShellState.activePlayer !== null && ShellState.activePlayer.trackTitle !== ""
                Layout.fillWidth: true; implicitHeight: 74; radius: 22
                color: Theme.tertiaryContainer

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10

                    Rectangle {
                        implicitWidth: 48; implicitHeight: 48; radius: 14
                        color: Theme.tertiary; clip: true
                        Image {
                            id: ccArt
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: ShellState.activePlayer ? ShellState.activePlayer.trackArtUrl : ""
                        }
                        Text {
                            visible: ccArt.status !== Image.Ready
                            anchors.centerIn: parent; text: "󰎈"; color: Theme.fgOnPrimary; font.family: Theme.font; font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        spacing: 2; Layout.fillWidth: true
                        Text {
                            text: ShellState.activePlayer ? (ShellState.activePlayer.trackTitle || I18n.s.unknownTrack) : ""
                            color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            elide: Text.ElideRight; Layout.fillWidth: true
                        }
                        Text {
                            text: ShellState.activePlayer ? (ShellState.activePlayer.trackArtist || ShellState.activePlayer.identity) : ""
                            color: Theme.tertiary; font.family: Theme.font; font.pixelSize: 10
                            elide: Text.ElideRight; Layout.fillWidth: true
                        }
                        // Barra di avanzamento live
                        Rectangle {
                            visible: ShellState.activePlayer && ShellState.activePlayer.length > 0
                            Layout.fillWidth: true; Layout.topMargin: 3; height: 4; radius: 2
                            color: "#40000000"
                            Rectangle {
                                width: ShellState.activePlayer && ShellState.activePlayer.length > 0
                                    ? Math.min(parent.width, parent.width * (ShellState.activePlayer.position / ShellState.activePlayer.length))
                                    : 0
                                height: parent.height; radius: 2; color: Theme.tertiary
                            }
                        }
                    }

                    Row {
                        spacing: 4
                        Rectangle {
                            width: 28; height: 28; radius: 14; color: "transparent"
                            Text { anchors.centerIn: parent; text: "󰒮"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 14 }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoPrevious) ShellState.activePlayer.previous() }
                        }
                        Rectangle {
                            width: 34; height: 34
                            radius: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? 11 : 17
                            color: Theme.tertiary
                            Behavior on radius { enabled: Config.animationsEnabled; NumberAnimation { duration: Motion.dur(180); easing.type: Easing.OutBack } }
                            Text { anchors.centerIn: parent; text: (ShellState.activePlayer && ShellState.activePlayer.isPlaying) ? "󰏤" : "󰐊"; color: Theme.fgOnPrimary; font.family: Theme.font; font.pixelSize: 15 }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canTogglePlaying) ShellState.activePlayer.togglePlaying() }
                        }
                        Rectangle {
                            width: 28; height: 28; radius: 14; color: "transparent"
                            Text { anchors.centerIn: parent; text: "󰒭"; color: Theme.fgOnTertiaryContainer; font.family: Theme.font; font.pixelSize: 14 }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (ShellState.activePlayer && ShellState.activePlayer.canGoNext) ShellState.activePlayer.next() }
                        }
                    }
                }
            }
        }
    }
}
