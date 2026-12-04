import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

// Lock, sleep, restart and log out as one segmented bar, then hold-to-power-off, in one
// row. Each shows its icon; on hover its name slides out and the button widens to fit,
// taking the room from the others
RowLayout {
    id: root
    spacing: Theme.padding
    Layout.fillWidth: true

    // Share of the row each button takes at rest: the four segments, then power
    readonly property var weights: [1, 1, 1, 1, 1.6]
    // From the parent's width, not this row's: the row's width follows these widths, so
    // using it would feed back into itself
    readonly property real space: (parent?.width ?? 0) - spacing - Theme.borderWidth * 2

    // The button with its hint open, or -1
    readonly property int open: {
        repeater.count
        for (let i = 0; i < repeater.count; i++)
            if (repeater.itemAt(i)?.revealed) return i
        return power.revealed ? 4 : -1
    }

    // Target width of each button
    readonly property var widths: {
        const total = weights.reduce((a, b) => a + b, 0)
        if (open < 0) return weights.map(w => space * w / total)
        const button = open < 4 ? repeater.itemAt(open) : power
        const want = Math.max(space * weights[open] / total, Math.ceil(button.fullWidth))
        const others = total - weights[open]
        return weights.map((w, i) => i === open ? want : (space - want) * w / others)
    }

    property var fromWidths: widths
    property var toWidths: widths
    property real progress: 1
    property int lastOpen: -1
    readonly property var current: toWidths.map((w, i) => fromWidths[i] + (w - fromWidths[i]) * progress)

    // Segment edges rounded to whole pixels. Each edge only moves one way during a change,
    // so rounding it never steps back; rounding each width instead made the bar's total
    // jump back and forth a few pixels every frame, and power with it
    readonly property var edges: {
        const e = [0]
        let sum = 0
        for (let i = 0; i < repeater.count; i++) {
            sum += current[i]
            e.push(Math.round(sum))
        }
        return e
    }

    onWidthsChanged: {
        if (open === lastOpen) {
            fromWidths = widths
            toWidths = widths
            progress = 1
            return
        }
        lastOpen = open
        fromWidths = current
        toWidths = widths
        slide.restart()
    }

    NumberAnimation {
        id: slide
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: 220
        easing.type: Easing.OutCubic
    }

    Rectangle {
        id: group
        Layout.preferredWidth: segments.implicitWidth + Theme.borderWidth * 2
        implicitHeight: segments.implicitHeight + Theme.borderWidth * 2
        radius: Theme.radius
        color: "transparent"
        border.width: Theme.borderWidth
        border.color: Theme.borderColorMuted

        RowLayout {
            id: segments
            anchors.fill: parent
            // Inside the outline, so a hovered segment doesn't cover it
            anchors.margins: Theme.borderWidth
            spacing: 0

            Repeater {
                id: repeater
                model: [
                    { icon: Theme.iconLockScreen, text: "Lock", command: ["qs", "ipc", "call", "lockscreen", "lock"] },
                    { icon: Theme.iconSuspend, text: "Sleep", command: ["qs", "ipc", "call", "lockscreen", "lockAndSuspend"] },
                    { icon: Theme.iconReboot, text: "Restart", command: ["systemctl", "reboot"] },
                    { icon: Theme.iconLogout, text: "Log out", command: ["mmsg", "dispatch", "quit"] }
                ]

                SessionButton {
                    id: segment
                    required property var modelData
                    required property int index
                    readonly property bool first: index === 0
                    readonly property bool last: index === repeater.count - 1
                    readonly property real outerRadius: group.radius - Theme.borderWidth

                    Layout.preferredWidth: (root.edges[index + 1] ?? 0) - (root.edges[index] ?? 0)

                    label: modelData.icon
                    hint: modelData.text
                    command: modelData.command
                    border.width: 0
                    // Round only the corners that meet the group's outline
                    radius: 0
                    topLeftRadius: first ? outerRadius : 0
                    bottomLeftRadius: first ? outerRadius : 0
                    topRightRadius: last ? outerRadius : 0
                    bottomRightRadius: last ? outerRadius : 0

                    Rectangle {
                        visible: !segment.first
                        width: Theme.borderWidth
                        height: parent.height
                        color: Theme.borderColorMuted
                    }
                }
            }
        }
    }

    SessionButton {
        id: power
        Layout.fillWidth: true

        label: Theme.iconPowerOff
        hint: "Hold to power off"
        command: ["systemctl", "poweroff"]
        holdDuration: 3000
    }
}
