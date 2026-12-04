import QtQuick
import QtQuick.Layouts

// One side of the bar: takes an equal share of the leftover width and hugs its content to
// the outer edge, clipping it if the bar runs out of room
Item {
    id: root

    property bool alignRight: false
    property real edgeMargin: 0
    property alias spacing: row.spacing
    default property alias content: row.data

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.horizontalStretchFactor: 1
    clip: true

    RowLayout {
        id: row
        anchors.left: root.alignRight ? undefined : root.left
        anchors.right: root.alignRight ? root.right : undefined
        anchors.leftMargin: root.edgeMargin
        anchors.rightMargin: root.edgeMargin
        anchors.verticalCenter: root.verticalCenter
    }
}
