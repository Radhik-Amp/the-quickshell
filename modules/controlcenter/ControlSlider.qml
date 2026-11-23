pragma ComponentBehavior:Bound 

import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

ColumnLayout {
    id: root
    property string label: ""
    property real value: 0
    property real from: 0
    property real to: 100
    // Shows a › button after the value that emits expand()
    property bool expandable: false
    signal moved(real value)
    signal expand()


    RowLayout {
        Layout.fillWidth: true
        StyledText {
            Layout.fillWidth: true
            text: "●" + " " + root.label
            elide: Text.ElideRight
        }
        StyledText {
            text: String(Math.round(root.value)).padStart(3, "0")
        }
        IconButton {
            visible: root.expandable
            implicitWidth: 20
            implicitHeight: 20
            text: Theme.iconChevronRight
            onClicked: root.expand()
        }
    }

    Slider {
        id: slider
        Layout.fillWidth: true
        topPadding: 10
        bottomPadding: 10
        from: root.from
        to: root.to
        value: root.value
        stepSize: 5
        snapMode: Slider.SnapAlways
        onMoved: root.moved(slider.value)
        wheelEnabled: true

        background: RowLayout {
            id: bar
            spacing: 2

            Repeater {
                model: 20
                Rectangle {
                    id: segment

                    required property int index
                    property bool countFilled: index < (slider.visualPosition * 20)

                    Layout.fillWidth: true
                    implicitHeight: 10

                    color: countFilled ? Qt.rgba(1, 1, 1, 1) : Qt.rgba(1, 1, 1, 0.15)
                    radius: 2
                    border.width: countFilled ? 1 : 0
                    border.color: countFilled ? Theme.borderColorMuted : "transparent"
                    

                }
            }

        }
        handle: Item {}

    }
    
}
