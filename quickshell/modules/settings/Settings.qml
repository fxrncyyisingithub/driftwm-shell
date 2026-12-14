import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../.."

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: setWin
        required property var modelData
        screen: modelData

        readonly property bool isTargetScreen: {
            if (ShellState.activeOutputName !== "") {
                return modelData.name === ShellState.activeOutputName;
            }
            return Quickshell.screens.length > 0 && modelData.name === Quickshell.screens[0].name;
        }
        readonly property bool activeHere: ShellState.settingsOpen && isTargetScreen

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: activeHere ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: activeHere || card.prog > 0.01

        property int activeTab: 0
        property string customHexInput: Config.matugenSource.startsWith("#") ? Config.matugenSource : "#D0BCFF"
        property string wallpaperInput: !Config.matugenSource.startsWith("#") ? Config.matugenSource : ""
        property string newBmLabel: ""
        property bool confirmReset: false

        readonly property var logoPresets: [
            { label: "Arch",     glyph: "󰣇" },
            { label: "Star",     glyph: "󰓎" },
            { label: "Rocket",   glyph: "󰓅" },
            { label: "Terminal", glyph: "" },
            { label: "Linux",    glyph: "" },
            { label: "Ghost",    glyph: "󰊠" }
        ]

        Process {
            id: filePickerProc
            command: [
                "sh", "-c",
                "if command -v zenity >/dev/null 2>&1; then zenity --file-selection --file-filter='Images | *.png *.jpg *.jpeg *.webp'; " +
                "elif command -v kdialog >/dev/null 2>&1; then kdialog --getopenfilename \"$HOME\" '*.png *.jpg *.jpeg *.webp'; fi"
            ]
            stdout: StdioCollector {
                onStreamFinished: {
                    const chosen = text.trim();
                    if (chosen !== "") {
                        setWin.wallpaperInput = chosen;
                        Config.matugenSource = chosen;
                        Config.save();
                        Theme.applySource(chosen);
                    }
                }
            }
        }

        Item {
            anchors.fill: parent
            focus: setWin.activeHere
            Keys.onEscapePressed: ShellState.closeAll()

            Rectangle {
                anchors.fill: parent
                color: "#99000000"
                opacity: card.prog
                MouseArea { anchors.fill: parent; onClicked: ShellState.closeAll() }
            }

            Rectangle {
                id: card
                property real prog: setWin.activeHere ? 1.0 : 0.0
                Behavior on prog { enabled: Config.animationsEnabled;
                    NumberAnimation {
                        duration: Config.animationsEnabled ? (setWin.activeHere ? 260 : 160) : 1
                        easing.type: setWin.activeHere ? Easing.OutExpo : Easing.InCubic
                    }
                }

                anchors.centerIn: parent
                width: Math.min(parent.width - 64, 940)
                height: Math.min(parent.height - 76, 620)
                radius: Config.cardRadius
                color: Theme.surfaceLow
                border.width: 1
                border.color: Theme.outlineVariant
                opacity: prog
                scale: 0.93 + 0.07 * prog

                MouseArea { anchors.fill: parent }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 16

                    // === SIDEBAR SINISTRA ===
                    Rectangle {
                        Layout.preferredWidth: 215
                        Layout.fillHeight: true
                        radius: Theme.shapeL
                        color: Theme.surfaceContainer

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10
                                Rectangle {
                                    implicitWidth: 38; implicitHeight: 38; radius: 19
                                    color: Theme.primaryContainer
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰒓"
                                        color: Theme.fgOnPrimaryContainer
                                        font.family: Theme.mono; font.pixelSize: 18
                                    }
                                }
                                ColumnLayout {
                                    spacing: 1; Layout.fillWidth: true
                                    Text {
                                        text: I18n.s.settingsTitle
                                        color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 14; font.bold: true
                                    }
                                    Text {
                                        text: setWin.modelData.name
                                        color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10
                                    }
                                }
                            }

                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.outlineVariant }

                            Repeater {
                                model: [
                                    { icon: "󰏘", label: I18n.s.appearance },
                                    { icon: "󰕮",     label: I18n.s.barSec },
                                    { icon: "󰍉",  label: I18n.s.launcherSec },
                                    { icon: "󰖨",  label: I18n.s.canvasSec },
                                    { icon: "󰍹",     label: I18n.s.systemSec }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    required property int index
                                    property bool sel: setWin.activeTab === index
                                    Layout.fillWidth: true
                                    implicitHeight: 38
                                    radius: 14
                                    color: sel ? Theme.primaryContainer : (navMa.containsMouse ? Theme.surfaceHigh : "transparent")

                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                                        Text {
                                            text: modelData.icon
                                            color: sel ? Theme.fgOnPrimaryContainer : Theme.primary
                                            font.family: Theme.mono; font.pixelSize: 14
                                        }
                                        Text {
                                            text: modelData.label
                                            color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                            font.family: Theme.font; font.pixelSize: 11; font.bold: sel
                                            elide: Text.ElideRight; Layout.fillWidth: true
                                        }
                                    }

                                    MouseArea {
                                        id: navMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { setWin.activeTab = index; setWin.confirmReset = false; }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 34
                                radius: 14
                                color: setWin.confirmReset ? Theme.error : (rstMa.containsMouse ? Theme.errorContainer : Theme.surfaceHigh)
                                Text {
                                    anchors.centerIn: parent
                                    text: setWin.confirmReset ? ("󰄬 " + I18n.s.yes) : ("󰑐 " + I18n.s.resetDefaults)
                                    color: setWin.confirmReset ? Theme.onError : (rstMa.containsMouse ? Theme.fgOnErrorContainer : Theme.error)
                                    font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                }
                                MouseArea {
                                    id: rstMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (!setWin.confirmReset) {
                                            setWin.confirmReset = true;
                                        } else {
                                            setWin.confirmReset = false;
                                            Config.resetDefaults();
                                            ShaderService.restoreOriginal();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // === CONTENUTO DESTRO ===
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.shapeL
                        color: Theme.surfaceContainer

                        Rectangle {
                            anchors { top: parent.top; right: parent.right; margins: 14 }
                            z: 10
                            implicitWidth: 32; implicitHeight: 32; radius: 16
                            color: clsMa.containsMouse ? Theme.surfaceMax : Theme.surfaceHigh
                            Text {
                                anchors.centerIn: parent
                                text: "󰅖"
                                color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 14
                            }
                            MouseArea {
                                id: clsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.closeAll()
                            }
                        }

                        // TAB 0: APPEARANCE & MATUGEN
                        Flickable {
                            visible: setWin.activeTab === 0
                            anchors.fill: parent; anchors.margins: 18; anchors.topMargin: 16
                            contentHeight: tab0Col.implicitHeight + 12
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds

                            ColumnLayout {
                                id: tab0Col
                                width: parent.width - 36
                                spacing: 14

                                Text {
                                    text: (I18n.s.appearance + " & " + I18n.s.matugenSec).toUpperCase()
                                    color: Theme.primary; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Repeater {
                                        model: [
                                            { label: "Primary",   bg: Theme.primary,            fg: Theme.onPrimary },
                                            { label: "Container", bg: Theme.primaryContainer,   fg: Theme.onPrimaryContainer },
                                            { label: "Secondary", bg: Theme.secondaryContainer, fg: Theme.onSecondaryContainer },
                                            { label: "Tertiary",  bg: Theme.tertiaryContainer,  fg: Theme.onTertiaryContainer },
                                            { label: "Error",     bg: Theme.errorContainer,     fg: Theme.onErrorContainer }
                                        ]
                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true; implicitHeight: 30; radius: 10
                                            color: modelData.bg
                                            Text {
                                                anchors.centerIn: parent; text: modelData.label
                                                color: modelData.fg; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 10
                                    Text { text: I18n.s.palette; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Row {
                                        spacing: 8
                                        Repeater {
                                            model: Theme.schemes
                                            delegate: Rectangle {
                                                required property var modelData
                                                required property int index
                                                implicitWidth: schTxt.implicitWidth + 20; implicitHeight: 30; radius: 15
                                                color: (!Theme.useCustomMatugen && Theme.schemeIndex === index) ? Theme.primaryContainer : Theme.surfaceHigh
                                                border.width: (!Theme.useCustomMatugen && Theme.schemeIndex === index) ? 1.5 : 1
                                                border.color: (!Theme.useCustomMatugen && Theme.schemeIndex === index) ? Theme.primary : Theme.outlineVariant
                                                Row {
                                                    id: schTxt; anchors.centerIn: parent; spacing: 6
                                                    Rectangle { width: 10; height: 10; radius: 5; anchors.verticalCenter: parent.verticalCenter; color: modelData.primary }
                                                    Text { text: modelData.name; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                                }
                                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setScheme(index) }
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: I18n.s.schemeType; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Repeater {
                                        model: [
                                            { id: "scheme-tonal-spot", label: "Tonal" },
                                            { id: "scheme-vibrant",    label: "Vibrant" },
                                            { id: "scheme-fidelity",   label: "Fidelity" },
                                            { id: "scheme-expressive", label: "Expressive" },
                                            { id: "scheme-monochrome", label: "Mono" }
                                        ]
                                        delegate: Rectangle {
                                            required property var modelData
                                            property bool sel: Config.matugenScheme === modelData.id
                                            Layout.fillWidth: true; implicitHeight: 30; radius: 10
                                            color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text {
                                                anchors.centerIn: parent; text: modelData.label
                                                color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                                font.family: Theme.font; font.pixelSize: 10; font.bold: sel
                                            }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: { Config.matugenScheme = modelData.id; Config.save(); if (Config.matugenSource !== "") Theme.applySource(Config.matugenSource); }
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: I18n.s.customColor; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Repeater {
                                        model: ["#D0BCFF", "#7BDFF2", "#A0D49B", "#FFB1C8", "#F9C74F", "#FF8A65"]
                                        delegate: Rectangle {
                                            required property string modelData
                                            width: 24; height: 24; radius: 12
                                            color: modelData
                                            border.width: setWin.customHexInput.toUpperCase() === modelData ? 2 : 0
                                            border.color: Theme.fgOnSurface
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: { setWin.customHexInput = modelData; Config.save(); Theme.applySource(modelData); }
                                            }
                                        }
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true; implicitHeight: 32; radius: 10
                                        color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                        TextInput {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: setWin.customHexInput
                                            color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 11
                                            onTextEdited: setWin.customHexInput = text
                                            Keys.onReturnPressed: { Config.save(); Theme.applySource(setWin.customHexInput.trim()); }
                                        }
                                    }
                                    Rectangle {
                                        implicitWidth: appColTxt.implicitWidth + 18; implicitHeight: 32; radius: 10
                                        color: Theme.primary
                                        Text { id: appColTxt; anchors.centerIn: parent; text: I18n.s.apply; color: Theme.onPrimary; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.save(); Theme.applySource(setWin.customHexInput.trim()); } }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 8
                                    Text { text: I18n.s.wallpaper; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Rectangle {
                                        Layout.fillWidth: true; implicitHeight: 32; radius: 10
                                        color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                        TextInput {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: setWin.wallpaperInput
                                            color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10
                                            onTextEdited: setWin.wallpaperInput = text
                                            Keys.onReturnPressed: if (setWin.wallpaperInput.trim() !== "") { Config.save(); Theme.applySource(setWin.wallpaperInput.trim()); }
                                        }
                                        Text {
                                            visible: setWin.wallpaperInput === ""
                                            anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 10
                                            text: "~/Pictures/wallpaper.png"
                                            color: Theme.fgOnSurfaceVariant; opacity: 0.75; font.family: Theme.mono; font.pixelSize: 10
                                        }
                                    }
                                    Rectangle {
                                        implicitWidth: 34; implicitHeight: 32; radius: 10
                                        color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                        Text { anchors.centerIn: parent; text: "󰉋"; color: Theme.primary; font.family: Theme.mono; font.pixelSize: 14 }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { filePickerProc.running = false; filePickerProc.running = true; } }
                                    }
                                    Rectangle {
                                        implicitWidth: appWpTxt.implicitWidth + 18; implicitHeight: 32; radius: 10
                                        color: Theme.secondaryContainer
                                        Text { id: appWpTxt; anchors.centerIn: parent; text: I18n.s.apply; color: Theme.fgOnSecondaryContainer; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (setWin.wallpaperInput.trim() !== "") { Config.save(); Theme.applySource(setWin.wallpaperInput.trim()); } }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.outlineVariant }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 10
                                    Text { text: I18n.s.cornerRadius; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Repeater {
                                        model: [16, 22, 28, 36]
                                        delegate: Rectangle {
                                            required property int modelData
                                            property bool sel: Config.cardRadius === modelData
                                            width: 52; height: 30; radius: 10
                                            color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text { anchors.centerIn: parent; text: `${modelData}px`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.cardRadius = modelData; Config.save(); } }
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                    Text { text: I18n.s.surfaceOpacity; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12 }
                                    Repeater {
                                        model: [0.80, 0.90, 0.94, 1.0]
                                        delegate: Rectangle {
                                            required property real modelData
                                            property bool sel: Math.abs(Config.surfaceOpacity - modelData) < 0.02
                                            width: 48; height: 30; radius: 10
                                            color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text { anchors.centerIn: parent; text: `${Math.round(modelData * 100)}%`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.surfaceOpacity = modelData; Config.save(); } }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 10
                                    Text { text: I18n.s.uiFontLabel; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                    Rectangle {
                                        Layout.fillWidth: true; implicitHeight: 32; radius: 10
                                        color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                        TextInput {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: Config.uiFont
                                            color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11
                                            onEditingFinished: { if (text.trim() !== "") { Config.uiFont = text.trim(); Config.save(); } }
                                        }
                                    }
                                    Text { text: I18n.s.monoFontLabel; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12 }
                                    Rectangle {
                                        Layout.fillWidth: true; implicitHeight: 32; radius: 10
                                        color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                        TextInput {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: Config.monoFont
                                            color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 11
                                            onEditingFinished: { if (text.trim() !== "") { Config.monoFont = text.trim(); Config.save(); } }
                                        }
                                    }
                                }
                            }
                        }

                        // TAB 1: BAR & LAYOUT
                        ColumnLayout {
                            visible: setWin.activeTab === 1
                            anchors.fill: parent; anchors.margins: 18; anchors.rightMargin: 52; spacing: 14

                            Text {
                                text: I18n.s.barSec.toUpperCase()
                                color: Theme.primary; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 10
                                Text { text: I18n.s.barPosition; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: [
                                        { id: "top",    label: I18n.s.positionTop },
                                        { id: "bottom", label: I18n.s.positionBottom }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        property bool sel: Config.barPosition === modelData.id
                                        width: 90; height: 32; radius: 12
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: modelData.label; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.barPosition = modelData.id; Config.save(); } }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                Text { text: I18n.s.clockFormat; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12 }
                                Repeater {
                                    model: ["HH:mm", "HH:mm:ss", "hh:mm AP"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        property bool sel: Config.clockFormat === modelData
                                        implicitWidth: cfTxt.implicitWidth + 16; height: 32; radius: 12
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { id: cfTxt; anchors.centerIn: parent; text: modelData; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                Config.clockFormat = modelData;
                                                Config.showClockSeconds = modelData.includes("ss");
                                                Config.save();
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.logoGlyph; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: setWin.logoPresets
                                    delegate: Rectangle {
                                        required property var modelData
                                        property bool chosen: Config.logoGlyph === modelData.glyph
                                        implicitWidth: 38; implicitHeight: 34; radius: 11
                                        color: chosen ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: modelData.glyph; color: chosen ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 16 }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.logoGlyph = modelData.glyph; Config.save(); } }
                                    }
                                }
                                Rectangle {
                                    Layout.fillWidth: true; implicitHeight: 34; radius: 11
                                    color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                    TextInput {
                                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                        verticalAlignment: TextInput.AlignVCenter
                                        text: Config.customHost
                                        color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11
                                        onEditingFinished: { Config.customHost = text.trim(); Config.save(); }
                                    }
                                    Text {
                                        visible: Config.customHost === ""
                                        anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 10
                                        text: I18n.s.hostTitle + " (user@driftwm)"
                                        color: Theme.fgOnSurfaceVariant; opacity: 0.75; font.family: Theme.font; font.pixelSize: 11
                                    }
                                }
                            }

                            Text {
                                text: I18n.s.modules.toUpperCase()
                                color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 3
                                columnSpacing: 10
                                rowSpacing: 10

                                Repeater {
                                    model: [
                                        { key: "barShowLogo",      label: "Launcher FAB",   val: Config.barShowLogo },
                                        { key: "barShowBookmarks", label: "Zone Bookmarks", val: Config.barShowBookmarks },
                                        { key: "barShowTasks",     label: "Taskbar",        val: Config.barShowTasks },
                                        { key: "barShowMedia",     label: "Media + Cava",   val: Config.barShowMedia },
                                        { key: "barShowCanvas",    label: "Canvas Radar",   val: Config.barShowCanvas },
                                        { key: "barShowTray",      label: "System Tray",    val: Config.barShowTray },
                                        { key: "barShowStatus",    label: "Status Pill",    val: Config.barShowStatus }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        implicitHeight: 38
                                        radius: 12
                                        color: modelData.val ? Theme.primaryContainer : Theme.surfaceHigh
                                        RowLayout {
                                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                            Text {
                                                text: modelData.label
                                                color: modelData.val ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface
                                                font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                                Layout.fillWidth: true
                                            }
                                            Text {
                                                text: modelData.val ? "ON" : "OFF"
                                                color: modelData.val ? Theme.primary : Theme.fgOnSurfaceVariant
                                                font.family: Theme.mono; font.pixelSize: 10; font.bold: true
                                            }
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                Config[modelData.key] = !Config[modelData.key];
                                                Config.save();
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // TAB 2: LAUNCHER
                        ColumnLayout {
                            visible: setWin.activeTab === 2
                            anchors.fill: parent; anchors.margins: 18; anchors.rightMargin: 52; spacing: 16

                            Text {
                                text: I18n.s.launcherSec.toUpperCase()
                                color: Theme.primary; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.width; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 180 }
                                Row {
                                    spacing: 8
                                    Repeater {
                                        model: [500, 580, 660, 740]
                                        delegate: Rectangle {
                                            required property int modelData
                                            property bool sel: Config.launcherWidth === modelData
                                            width: 62; height: 34; radius: 12
                                            color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text { anchors.centerIn: parent; text: `${modelData}px`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 11; font.bold: sel }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.launcherWidth = modelData; Config.save(); } }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.visibleRows; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 180 }
                                Row {
                                    spacing: 8
                                    Repeater {
                                        model: [5, 7, 9, 11]
                                        delegate: Rectangle {
                                            required property int modelData
                                            property bool sel: Config.launcherMaxRows === modelData
                                            width: 52; height: 34; radius: 12
                                            color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                            Text { anchors.centerIn: parent; text: `${modelData}`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 11; font.bold: sel }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.launcherMaxRows = modelData; Config.save(); } }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.showSubtitles; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 62; implicitHeight: 32; radius: 16
                                    color: Config.launcherShowSubtitles ? Theme.primary : Theme.surfaceHigh
                                    Text { anchors.centerIn: parent; text: Config.launcherShowSubtitles ? "ON" : "OFF"; color: Config.launcherShowSubtitles ? Theme.fgOnPrimary : Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 11; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.launcherShowSubtitles = !Config.launcherShowSubtitles; Config.save(); } }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // TAB 3: CANVAS & SHADER STUDIO
                        ColumnLayout {
                            visible: setWin.activeTab === 3
                            anchors.fill: parent; anchors.margins: 18; anchors.rightMargin: 52; spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "󰖨  " + I18n.s.shaderStudio.toUpperCase()
                                    color: Theme.primary; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    implicitWidth: restShTxt.implicitWidth + 18; implicitHeight: 28; radius: 14
                                    color: restShMa.containsMouse ? Theme.secondaryContainer : Theme.surfaceHigh
                                    Text { id: restShTxt; anchors.centerIn: parent; text: I18n.s.restoreShader; color: restShMa.containsMouse ? Theme.fgOnSecondaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: true }
                                    MouseArea { id: restShMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShaderService.restoreOriginal() }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.shaderPreset; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: [
                                        { id: "deep-space",        label: "Gemini Space" },
                                        { id: "nebula-calm",       label: "Nebula Calm" },
                                        { id: "starfield-minimal", label: "Stars Only" },
                                        { id: "pure-void",         label: "Pure Void" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        property bool sel: Config.shaderPreset === modelData.id
                                        Layout.fillWidth: true; implicitHeight: 32; radius: 11
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: modelData.label; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.shaderPreset = modelData.id; Config.save(); ShaderService.scheduleApply(); } }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.ecoMode; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 60; implicitHeight: 28; radius: 14
                                    color: Config.shaderEco ? Theme.primary : Theme.surfaceHigh
                                    Text { anchors.centerIn: parent; text: Config.shaderEco ? "ON" : "OFF"; color: Config.shaderEco ? Theme.fgOnPrimary : Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.shaderEco = !Config.shaderEco; Config.save(); ShaderService.scheduleApply(); } }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.animationSpeed; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: [0.0, 0.5, 1.0, 1.5, 2.2]
                                    delegate: Rectangle {
                                        required property real modelData
                                        property bool sel: Math.abs(Config.shaderSpeed - modelData) < 0.05
                                        Layout.fillWidth: true; implicitHeight: 28; radius: 10
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: `${modelData}x`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.shaderSpeed = modelData; Config.save(); ShaderService.scheduleApply(); } }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.starIntensity; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: [0.4, 0.7, 1.0, 1.4, 1.8]
                                    delegate: Rectangle {
                                        required property real modelData
                                        property bool sel: Math.abs(Config.shaderStarIntensity - modelData) < 0.05
                                        Layout.fillWidth: true; implicitHeight: 28; radius: 10
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: `${Math.round(modelData * 100)}%`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.shaderStarIntensity = modelData; Config.save(); ShaderService.scheduleApply(); } }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.starDensity; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 150 }
                                Repeater {
                                    model: [0.4, 0.7, 1.0, 1.4, 1.8]
                                    delegate: Rectangle {
                                        required property real modelData
                                        property bool sel: Math.abs(Config.shaderStarDensity - modelData) < 0.05
                                        Layout.fillWidth: true; implicitHeight: 28; radius: 10
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: `${Math.round(modelData * 100)}%`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.shaderStarDensity = modelData; Config.save(); ShaderService.scheduleApply(); } }
                                    }
                                }
                            }

                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.outlineVariant }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.bookmarksTitle.toUpperCase(); color: Theme.primary; font.family: Theme.font; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 120; implicitHeight: 28; radius: 10
                                    color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                    TextInput {
                                        anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                        verticalAlignment: TextInput.AlignVCenter
                                        text: setWin.newBmLabel
                                        color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 10
                                        onTextEdited: setWin.newBmLabel = text
                                    }
                                    Text {
                                        visible: setWin.newBmLabel === ""
                                        anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 8
                                        text: I18n.s.bookmarkName
                                        color: Theme.fgOnSurfaceVariant; opacity: 0.7; font.family: Theme.font; font.pixelSize: 10
                                    }
                                }
                                Rectangle {
                                    implicitWidth: svBmTxt.implicitWidth + 16; implicitHeight: 28; radius: 10
                                    color: Theme.primaryContainer
                                    Text { id: svBmTxt; anchors.centerIn: parent; text: `󰐕 [${ShellState.camX}, ${ShellState.camY}]`; color: Theme.fgOnPrimaryContainer; font.family: Theme.mono; font.pixelSize: 10; font.bold: true }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            const nm = setWin.newBmLabel.trim() !== "" ? setWin.newBmLabel.trim() : ("Z" + (ShellState.bookmarks.length + 1));
                                            ShellState.addBookmark(nm, ShellState.camX, ShellState.camY);
                                            setWin.newBmLabel = "";
                                        }
                                    }
                                }
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 8
                                Repeater {
                                    model: ShellState.bookmarks
                                    delegate: Rectangle {
                                        required property var modelData
                                        implicitWidth: bmChipRow.implicitWidth + 16
                                        implicitHeight: 28
                                        radius: 14
                                        color: Theme.surfaceHigh
                                        border.width: 1; border.color: Theme.outlineVariant
                                        Row {
                                            id: bmChipRow; anchors.centerIn: parent; spacing: 6
                                            Text { text: `${modelData.icon} ${modelData.label} [${modelData.x}, ${modelData.y}]`; color: Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10 }
                                            Text {
                                                visible: !(["1", "2", "3", "4"].includes(String(modelData.id)))
                                                text: "󰆴"
                                                color: Theme.error; font.family: Theme.mono; font.pixelSize: 10
                                                MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.removeBookmark(modelData.id) }
                                            }
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // TAB 4: SYSTEM & SHORTCUTS
                        ColumnLayout {
                            visible: setWin.activeTab === 4
                            anchors.fill: parent; anchors.margins: 18; anchors.rightMargin: 52; spacing: 14

                            Text {
                                text: I18n.s.systemSec.toUpperCase()
                                color: Theme.primary; font.family: Theme.font; font.pixelSize: 11; font.bold: true
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.languageLabel; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 160 }
                                Repeater {
                                    model: [
                                        { id: "auto", label: "Auto" },
                                        { id: "it",   label: "Italiano" },
                                        { id: "en",   label: "English" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        property bool sel: Config.language === modelData.id
                                        width: 84; height: 32; radius: 12
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: modelData.label; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { I18n.setLang(modelData.id); Config.save(); } }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.animations; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 62; implicitHeight: 30; radius: 15
                                    color: Config.animationsEnabled ? Theme.primary : Theme.surfaceHigh
                                    Text { anchors.centerIn: parent; text: Config.animationsEnabled ? "ON" : "OFF"; color: Config.animationsEnabled ? Theme.fgOnPrimary : Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.animationsEnabled = !Config.animationsEnabled; Config.save(); } }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 12
                                Text { text: I18n.s.syncMatugen; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 62; implicitHeight: 30; radius: 15
                                    color: Config.syncMatugen ? Theme.primary : Theme.surfaceHigh
                                    Text { anchors.centerIn: parent; text: Config.syncMatugen ? "ON" : "OFF"; color: Config.syncMatugen ? Theme.fgOnPrimary : Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.syncMatugen = !Config.syncMatugen; Config.save(); } }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8
                                Text { text: I18n.s.notificationsTitle + " (ms)"; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.preferredWidth: 160 }
                                Repeater {
                                    model: [3000, 5000, 8000, 12000]
                                    delegate: Rectangle {
                                        required property int modelData
                                        property bool sel: Config.notificationsTimeout === modelData
                                        width: 56; height: 30; radius: 10
                                        color: sel ? Theme.primaryContainer : Theme.surfaceHigh
                                        Text { anchors.centerIn: parent; text: `${modelData / 1000}s`; color: sel ? Theme.fgOnPrimaryContainer : Theme.fgOnSurface; font.family: Theme.mono; font.pixelSize: 10; font.bold: sel }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Config.notificationsTimeout = modelData; Config.save(); } }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 10
                                Text { text: I18n.s.keybinds; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: kbTxt.implicitWidth + 20; implicitHeight: 32; radius: 14
                                    color: Theme.secondaryContainer
                                    Text { id: kbTxt; anchors.centerIn: parent; text: "󰌌  " + I18n.s.actKeybinds + " (Super+F1)"; color: Theme.fgOnSecondaryContainer; font.family: Theme.font; font.pixelSize: 11; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggleCheatsheet() }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 54; radius: 14
                                color: Theme.surfaceHigh; border.width: 1; border.color: Theme.outlineVariant
                                RowLayout {
                                    anchors.fill: parent; anchors.margins: 12; spacing: 10
                                    Text { text: "󰋼"; color: Theme.primary; font.family: Theme.mono; font.pixelSize: 18 }
                                    ColumnLayout {
                                        spacing: 1; Layout.fillWidth: true
                                        Text { text: "driftwm-m3-dots  ·  Material 3 Expressive Shell"; color: Theme.fgOnSurface; font.family: Theme.font; font.pixelSize: 11; font.bold: true }
                                        Text { text: I18n.s.aboutText + (CavaService.cavaInstalled ? "  ·  Cava Ready" : ""); color: Theme.fgOnSurfaceVariant; font.family: Theme.mono; font.pixelSize: 10 }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
