import qs.config
import qs.services
import QtQuick

// Publishes the screen x of `target`'s centre to Panels under `name`, so that panel can
// tether itself beneath the bar item that opens it
QtObject {
    id: root

    required property string name
    required property Item target

    readonly property real centerX: {
        // mapToItem is not reactive; touch the geometry it depends on
        target.x; target.width; target.parent?.x; target.parent?.width;
        return target.mapToItem(null, target.width / 2, 0).x + Theme.padding
    }

    onCenterXChanged: Panels.setPosition(name, centerX)
    Component.onCompleted: Panels.setPosition(name, centerX)
}
