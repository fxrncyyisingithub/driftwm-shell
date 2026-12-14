pragma Singleton
import Quickshell
import QtQuick
import ".."

// Centralised Material 3 Expressive motion tokens.
// Panels should never hard-code a duration or easing curve again.
Singleton {
    id: motion

    readonly property bool enabled: Config.animationsEnabled

    // Duration scale (ms). dur() collapses to 0 when animations are disabled.
    readonly property int instant: 0
    readonly property int short1: dur(50)
    readonly property int short2: dur(100)
    readonly property int short3: dur(150)
    readonly property int short4: dur(200)
    readonly property int medium1: dur(250)
    readonly property int medium2: dur(300)
    readonly property int medium3: dur(350)
    readonly property int medium4: dur(400)
    readonly property int long1: dur(450)
    readonly property int long2: dur(500)
    readonly property int long3: dur(550)
    readonly property int long4: dur(600)
    readonly property int expressive: dur(500)

    // Friendly aliases.
    readonly property int fast: short3
    readonly property int normal: medium1
    readonly property int slow: medium3
    readonly property int slower: long2

    function dur(ms) {
        return Config.animationsEnabled ? ms : 0;
    }

    // Easing curves. `emphasized` is the M3 Expressive default for entrances.
    readonly property int linear: Easing.Linear
    readonly property int standard: Easing.OutCubic
    readonly property int standardIn: Easing.InCubic
    readonly property int standardInOut: Easing.InOutCubic
    readonly property int emphasized: Easing.OutQuint
    readonly property int emphasizedDecelerate: Easing.OutExpo
    readonly property int emphasizedAccelerate: Easing.InCubic
    readonly property int overshoot: Easing.OutBack
    readonly property int anticipate: Easing.InBack

    // Spring presets for SpringAnimation.
    readonly property real springStiffness: 4.2
    readonly property real springDamping: 0.42
    readonly property real springMass: 1.0
    readonly property real springEpsilon: 0.001

    readonly property real expressiveSpring: 3.6
    readonly property real expressiveDamping: 0.36

    readonly property real snappySpring: 6.2
    readonly property real snappyDamping: 0.55
}
