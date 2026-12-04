import Quickshell
import QtQuick
import qs.config

Rectangle {
    id: root
    // Button that runs `command`, optionally only after holding for holdDuration ms.

    property string label
    // Optional text that slides out beside the label while the button is hovered
    property string hint: ""
    // Bound to hover; set it to show the hint without hovering
    property bool revealed: hint !== "" && hover.hovered
    // Width that fits the label and the open hint
    readonly property real fullWidth: sessionText.implicitWidth
        + (hint !== "" ? hintText.implicitWidth + Theme.spaceSm : 0) + Theme.padding * 2
    property list<string> command

    property int holdDuration: 0
    property real holdProgress: 0

    implicitHeight: sessionText.implicitHeight + Theme.padding * 2

    radius: Theme.radius
    color: hover.hovered ? Theme.buttonColorHovered : "transparent"
    border.width: Theme.borderWidth
    border.color: Theme.borderColorMuted

    function cancelHold() {
        holdTimer.stop()
        holdAnimation.stop()
        holdProgress = 0
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width * root.holdProgress
        radius: root.radius
        color: Theme.borderColor
    }

    // Label and hint stay centred together, so the label moves aside as the hint opens
    Item {
        anchors.centerIn: parent
        width: sessionText.implicitWidth + reveal.width
        height: sessionText.implicitHeight

        StyledText {
            id: sessionText
            text: root.label
        }

        Item {
            id: reveal
            x: sessionText.implicitWidth
            height: parent.height
            width: root.revealed ? hintText.implicitWidth + Theme.spaceSm : 0
            clip: true

            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

            // Pinned to the right edge of the growing clip, so it slides out from behind the label
            StyledText {
                id: hintText
                x: reveal.width - implicitWidth
                text: root.hint
                opacity: root.revealed ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }
        }
    }

    NumberAnimation {
        id: holdAnimation
        target: root
        property: "holdProgress"
        from: 0
        to: 1
        duration: holdDuration
    }

    Timer {
        id: holdTimer
        interval: root.holdDuration
        onTriggered: {
            root.holdProgress = 0
            Quickshell.execDetached(root.command)
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
        onPressedChanged: {
            if (root.holdDuration === 0) return
            if (pressed) { holdTimer.start(); holdAnimation.start() }
            else root.cancelHold()
        }
        onTapped: if (root.holdDuration === 0) Quickshell.execDetached(root.command)
    }
}
