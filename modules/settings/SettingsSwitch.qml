import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    // Labelled on/off pill switch.

    property string label
    property string status
    property bool checked: false
    signal toggled()

    spacing: Theme.spaceSm

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        StyledText {
            text: root.label
            font.bold: true
        }
        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.status
            color: Theme.textMuted
            font.pixelSize: Theme.fontSize - 3
            elide: Text.ElideRight
        }
    }

    Rectangle {
        id: track
        implicitWidth: 40
        implicitHeight: 22
        radius: height / 2
        color: root.checked ? Theme.borderColor : hover.hovered ? Theme.buttonColorHovered : "transparent"
        border.width: Theme.borderWidth
        border.color: root.checked ? Theme.borderColor : Theme.borderColorMuted
        Behavior on color { ColorAnimation { duration: 120 } }

        Rectangle {
            width: track.height - 6
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? track.width - width - 3 : 3
            color: root.checked ? Theme.background : Theme.borderColor
            Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: root.toggled()
        }
    }
}
