import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string icon
    property string label
    property string status
    property bool active: false
    property bool expandable: false
    readonly property int chevronWidth: expandable ? 26 : 0
    signal clicked()
    signal expand()


    readonly property color fg: active ? Theme.background : Theme.borderColor
    readonly property color dim: active ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(1, 1, 1, 0.45)

    implicitHeight: content.implicitHeight + 4
    width: statusLength.width 
    radius: Theme.radius
    border.width: Theme.borderWidth
    border.color: active || hover.hovered ? Theme.borderColor : Theme.borderColorMuted
    color: active
        ? Theme.borderColor
        : (hover.hovered ? Theme.buttonColorHovered : "transparent")

    scale: tap.pressed ? 0.96 : 1

    TextMetrics {
        id: statusLength
        text: "connected"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }
    Behavior on scale { NumberAnimation { duration: 80 } }
    

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        id: tap
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: eventPoint => {
            if (eventPoint.position.x < root.width - root.chevronWidth) root.clicked()
        }
    }

    Item {
        id: chevron
        visible: root.expandable
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: root.chevronWidth

        Rectangle {
            anchors.fill: parent
            anchors.margins: Theme.borderWidth
            topRightRadius: root.radius
            bottomRightRadius: root.radius
            color: !chevronHover.hovered ? "transparent"
                 : root.active ? Qt.rgba(0, 0, 0, 0.12) : Theme.buttonColorHovered
        }

        Rectangle {
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
            }
            width: 1
            height: parent.height - 16
            color: root.dim
        }

        StyledText {
            anchors.centerIn: parent
            text: Theme.iconChevronRight
            color: root.fg
        }

        HoverHandler { id: chevronHover; cursorShape: Qt.PointingHandCursor }
        TapHandler {
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: root.expand()
        }
    }

    ColumnLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            margins: 8
            rightMargin: 8 + root.chevronWidth
        }
        spacing: 2

        StyledText { text: root.icon; color: root.fg; font.pixelSize: Theme.fontSize + 4 }
        StyledText { text: root.label; color: root.fg }
        StyledText {
            Layout.fillWidth: true
            text: root.status
            color: root.dim
            font.pixelSize: Theme.fontSize - 1
            elide: Text.ElideRight
        }
    }
}   
