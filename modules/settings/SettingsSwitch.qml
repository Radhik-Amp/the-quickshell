pragma ComponentBehavior: Bound

import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    // on/off switch: uppercase label, ▸ status readout and an OFF/ON rocker.

    property string label
    property string status
    property bool checked: false
    signal toggled()

    property bool pending: false
    onCheckedChanged: pending = false

    spacing: Theme.spaceSm

    Timer {
        running: root.pending
        interval: 4000
        onTriggered: root.pending = false
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        StyledText {
            text: root.label
            font.bold: true
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2
        }
        StyledText {
            Layout.fillWidth: true
            visible: root.status !== ""
            text: "▸ " + root.status
            color: Theme.textMuted
            font.pixelSize: Theme.fontSize - 3
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1
            elide: Text.ElideRight
        }
    }

    RowLayout {
        Layout.fillWidth: false
        spacing: 0

        Repeater {
            id: cells
            model: [
                { label: "OFF", on: false },
                { label: "ON", on: true }
            ]

            Rectangle {
                id: cell
                required property var modelData
                required property int index
                readonly property bool active: modelData.on === root.checked
                readonly property bool requested: root.pending && !active

                implicitWidth: 46
                implicitHeight: 26
                topLeftRadius: index === 0 ? Theme.radius : 0
                bottomLeftRadius: index === 0 ? Theme.radius : 0
                topRightRadius: index === cells.count - 1 ? Theme.radius : 0
                bottomRightRadius: index === cells.count - 1 ? Theme.radius : 0
                border.width: Theme.borderWidth
                border.color: Theme.borderColorMuted
                color: active ? Theme.borderColor
                     : hover.hovered ? Theme.buttonColorHovered
                     : "transparent"
                Behavior on color { ColorAnimation { duration: 90 } }

                StyledText {
                    anchors.centerIn: parent
                    text: cell.modelData.label
                    color: cell.active ? Theme.background : Theme.textMuted
                    font.pixelSize: Theme.fontSize - 3
                    font.bold: cell.active
                    font.letterSpacing: 1
                }

                // Brief white flash when this cell takes over
                Rectangle {
                    id: flash
                    anchors.fill: parent
                    topLeftRadius: cell.topLeftRadius
                    bottomLeftRadius: cell.bottomLeftRadius
                    topRightRadius: cell.topRightRadius
                    bottomRightRadius: cell.bottomRightRadius
                    color: Theme.text
                    opacity: 0

                    NumberAnimation on opacity {
                        id: flashAnim
                        running: false
                        from: 0.6
                        to: 0
                        duration: 180
                        easing.type: Easing.OutQuad
                    }
                }

                // Blinking outline on the cell that was asked for, until the state lands
                Rectangle {
                    anchors.fill: parent
                    visible: cell.requested
                    topLeftRadius: cell.topLeftRadius
                    bottomLeftRadius: cell.bottomLeftRadius
                    topRightRadius: cell.topRightRadius
                    bottomRightRadius: cell.bottomRightRadius
                    color: "transparent"
                    border.width: Theme.borderWidth
                    border.color: Theme.borderColor

                    SequentialAnimation on opacity {
                        running: cell.requested
                        loops: Animation.Infinite
                        alwaysRunToEnd: false
                        NumberAnimation { from: 1; to: 0.35; duration: 400 }
                        NumberAnimation { from: 0.35; to: 1; duration: 400 }
                    }
                }

                Connections {
                    target: root
                    function onCheckedChanged(): void {
                        if (cell.active) flashAnim.restart()
                    }
                }

                HoverHandler {
                    id: hover
                    cursorShape: cell.active ? Qt.ArrowCursor : Qt.PointingHandCursor
                }
                TapHandler {
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    onTapped: {
                        if (cell.active || root.pending) return
                        root.pending = true
                        root.toggled()
                    }
                }
            }
        }
    }
}
