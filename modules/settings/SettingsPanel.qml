pragma ComponentBehavior: Bound

import qs.config
import qs.components
import qs.services
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

TetheredPanel {
    id: root
    // Deeper network, Bluetooth and audio controls, opened from the control center's chevrons
    // or `qs ipc call settings open <tab>`.

    readonly property var tabs: [
        { id: "network", label: "Network" },
        { id: "bluetooth", label: "Bluetooth" },
        { id: "audio", label: "Audio" }
    ]

    name: "settings"
    focusMode: WlrKeyboardFocus.Exclusive
    panelWidth: 460
    spacing: Theme.padding

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        IconButton {
            implicitWidth: 30
            implicitHeight: 30
            text: Theme.iconChevronLeft
            font.pixelSize: 18
            onClicked: Panels.open("control")
        }

        RowLayout {
            id: tabStrip
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                id: tabRepeater
                model: root.tabs

                Rectangle {
                    id: tab
                    required property var modelData
                    required property int index
                    readonly property bool current: SettingsState.tab === modelData.id

                    Layout.fillWidth: true
                    implicitHeight: 30
                    topLeftRadius: index === 0 ? Theme.radius : 0
                    bottomLeftRadius: index === 0 ? Theme.radius : 0
                    topRightRadius: index === tabRepeater.count - 1 ? Theme.radius : 0
                    bottomRightRadius: index === tabRepeater.count - 1 ? Theme.radius : 0
                    border.width: Theme.borderWidth
                    border.color: Theme.borderColorMuted
                    color: current ? Theme.borderColor
                         : hover.hovered ? Theme.buttonColorHovered
                         : "transparent"

                    StyledText {
                        anchors.centerIn: parent
                        text: tab.modelData.label
                        color: tab.current ? Theme.background : Theme.text
                    }

                    HoverHandler {
                        id: hover
                        cursorShape: tab.current ? Qt.ArrowCursor : Qt.PointingHandCursor
                    }
                    TapHandler {
                        onTapped: SettingsState.tab = tab.modelData.id
                    }
                }
            }
        }
    }

    // Fixed height so the panel doesn't resize as lists fill in or tabs change
    StackLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: 440
        currentIndex: Math.max(0, root.tabs.findIndex(t => t.id === SettingsState.tab))

        NetworkTab {
            active: root.shown && SettingsState.tab === "network"
        }
        BluetoothTab {
            active: root.shown && SettingsState.tab === "bluetooth"
        }
        AudioTab {}
    }
}
