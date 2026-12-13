pragma Singleton
import Quickshell
import QtQuick

Singleton {
    id: theme

    readonly property string font: "JetBrainsMono Nerd Font"
    property int schemeIndex: 0

    readonly property var schemes: [
        {
            name: "Violet",
            icon: "󰏘",
            surface:              "#f0141218",
            surfaceLow:           "#f71D1B20",
            surfaceContainer:     "#eb211F26",
            surfaceHigh:          "#2B2930",
            surfaceMax:           "#36343B",
            primary:              "#D0BCFF",
            fgOnPrimary:            "#381E72",
            primaryContainer:     "#4F378B",
            fgOnPrimaryContainer:   "#EADDFF",
            secondary:            "#CCC2DC",
            secondaryContainer:   "#4A4458",
            fgOnSecondaryContainer: "#E8DEF8",
            tertiary:             "#EFB8C8",
            tertiaryContainer:    "#633B48",
            fgOnTertiaryContainer:  "#FFD8E4",
            fgOnSurface:            "#E6E0E9",
            fgOnSurfaceVariant:     "#CAC4D0",
            outlineVariant:       "#49454F"
        },
        {
            name: "Rose",
            icon: "󰔤",
            surface:              "#f0181114",
            surfaceLow:           "#f721191D",
            surfaceContainer:     "#eb261D21",
            surfaceHigh:          "#31272B",
            surfaceMax:           "#3C3236",
            primary:              "#FFB0C8",
            fgOnPrimary:            "#5E1133",
            primaryContainer:     "#7B2949",
            fgOnPrimaryContainer:   "#FFD9E2",
            secondary:            "#E3BDC6",
            secondaryContainer:   "#5A3F47",
            fgOnSecondaryContainer: "#FFD9E2",
            tertiary:             "#F0BC95",
            tertiaryContainer:    "#623F20",
            fgOnTertiaryContainer:  "#FFDCBE",
            fgOnSurface:            "#EFDFE2",
            fgOnSurfaceVariant:     "#D5C2C6",
            outlineVariant:       "#514347"
        },
        {
            name: "Sage",
            icon: "󰌪",
            surface:              "#f0111412",
            surfaceLow:           "#f7191D1A",
            surfaceContainer:     "#eb1D221E",
            surfaceHigh:          "#272D28",
            surfaceMax:           "#323833",
            primary:              "#9DD49F",
            fgOnPrimary:            "#053912",
            primaryContainer:     "#205028",
            fgOnPrimaryContainer:   "#B8F1BA",
            secondary:            "#B9CCB5",
            secondaryContainer:   "#3B4B39",
            fgOnSecondaryContainer: "#D5E8D0",
            tertiary:             "#A1CED5",
            tertiaryContainer:    "#1F4D53",
            fgOnTertiaryContainer:  "#BCEBF2",
            fgOnSurface:            "#E1E3DE",
            fgOnSurfaceVariant:     "#C2C9BD",
            outlineVariant:       "#424940"
        },
        {
            name: "Indigo",
            icon: "󰖔",
            surface:              "#f011131A",
            surfaceLow:           "#f7191C24",
            surfaceContainer:     "#eb1E212B",
            surfaceHigh:          "#282B36",
            surfaceMax:           "#333642",
            primary:              "#B3C5FF",
            fgOnPrimary:            "#122B6B",
            primaryContainer:     "#2D4383",
            fgOnPrimaryContainer:   "#DBE1FF",
            secondary:            "#C2C6DC",
            secondaryContainer:   "#424659",
            fgOnSecondaryContainer: "#DEE2F9",
            tertiary:             "#E2BBDB",
            tertiaryContainer:    "#5B3D58",
            fgOnTertiaryContainer:  "#FFD7F7",
            fgOnSurface:            "#E2E2EC",
            fgOnSurfaceVariant:     "#C5C6D0",
            outlineVariant:       "#44464F"
        }
    ]

    readonly property var current: schemes[schemeIndex]

    readonly property color surface:              current.surface
    readonly property color surfaceLow:           current.surfaceLow
    readonly property color surfaceContainer:     current.surfaceContainer
    readonly property color surfaceHigh:          current.surfaceHigh
    readonly property color surfaceMax:           current.surfaceMax
    readonly property color primary:              current.primary
    readonly property color fgOnPrimary:            current.fgOnPrimary
    readonly property color primaryContainer:     current.primaryContainer
    readonly property color fgOnPrimaryContainer:   current.fgOnPrimaryContainer
    readonly property color secondary:            current.secondary
    readonly property color secondaryContainer:   current.secondaryContainer
    readonly property color fgOnSecondaryContainer: current.fgOnSecondaryContainer
    readonly property color tertiary:             current.tertiary
    readonly property color tertiaryContainer:    current.tertiaryContainer
    readonly property color fgOnTertiaryContainer:  current.fgOnTertiaryContainer
    readonly property color fgOnSurface:            current.fgOnSurface
    readonly property color fgOnSurfaceVariant:     current.fgOnSurfaceVariant
    readonly property color outlineVariant:       current.outlineVariant
    readonly property color error:                "#F2B8B5"
    readonly property color errorContainer:       "#8C1D18"
    readonly property color fgOnErrorContainer:     "#F9DEDC"

    function setScheme(idx) {
        schemeIndex = ((idx % schemes.length) + schemes.length) % schemes.length;
        const s = schemes[schemeIndex];
        Quickshell.execDetached([
            Quickshell.env("HOME") + "/.config/driftwm/scripts/sync-theme.sh",
            s.primary, s.primaryContainer, s.tertiary, s.surfaceLow.replace(/^#../, "#"), s.outlineVariant
        ]);
    }

    function cycleTheme() {
        setScheme(schemeIndex + 1);
    }
}
