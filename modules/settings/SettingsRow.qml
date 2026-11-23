import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    // Outlined list row: icon, title, muted subtitle and trailing buttons (the default slot).

    property string icon
    property string title
    property string subtitle
    property bool active: false
    property bool clickable: true
    property bool busy: false
    property real iconWidth: Theme.fontSize + 6
    default property alias trailing: trailingRow.data
    signal clicked()

    implicitHeight: Math.max(40, content.implicitHeight + Theme.spaceSm * 2)
    radius: Theme.radius
    color: active ? Theme.tagActive
         : hover.hovered && clickable ? Theme.tagHover
         : "transparent"
    border.width: Theme.borderWidth
    border.color: active ? Theme.tagBorderActive : Theme.borderColorMuted
    opacity: busy ? 0.6 : 1

    HoverHandler {
        id: hover
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    }
    TapHandler {
        enabled: root.clickable
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: eventPoint => {
            const p = trailingRow.mapFromItem(root, eventPoint.position.x, eventPoint.position.y)
            if (!trailingRow.contains(p)) root.clicked()
        }
    }

    RowLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: Theme.spaceSm
            rightMargin: Theme.spaceXs
        }
        spacing: Theme.spaceSm

        GlyphText {
            Layout.preferredWidth: root.iconWidth
            visible: root.icon !== ""
            text: root.icon
            font.pixelSize: Theme.fontSize + 2
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                color: Theme.textMuted
                font.pixelSize: Theme.fontSize - 3
                elide: Text.ElideRight
            }
        }

        RowLayout {
            id: trailingRow
            Layout.fillWidth: false
            spacing: 0
        }
    }
}
