import qs.config
import qs.services
import qs.components
import Quickshell
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

TetheredPanel {
    id: root

    name: "control"
    focusMode: WlrKeyboardFocus.Exclusive
    panelWidth: 540

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    ControlHeader {}

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.divider
    }


    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.padding

        Rectangle {
            Layout.preferredWidth: (root.panelWidth - Theme.padding * 3) / 2 
            Layout.fillHeight: true
            color: "transparent"
            radius: Theme.radius
            border.color: Theme.borderColorMuted
            border.width: Theme.borderWidth

            ColumnLayout {
                id: content
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    margins: Theme.padding
                }
                StyledText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "hh:mm:ss AP")
                    font.pixelSize: 32
                }

                StyledText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "MMMM yyyy")
                    font.pixelSize: 24
                    color: Qt.rgba(1, 1, 1, 0.85)
                }

                ControlClock {}
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                uniformCellWidths: true

                ControlToggle {
                    Layout.fillWidth: true
                    readonly property var wifiNet: Wifi.activeNetwork
                    icon: Ethernet.connected ? Theme.iconEthernet : wifiNet ? Theme.iconWifi : Theme.iconWifiOff
                    label: "Network"
                    status: Ethernet.connected ? "Wired"
                          : wifiNet ? wifiNet.name
                          : Networking.wifiEnabled ? "not connected" : "off"
                    active: Networking.wifiEnabled
                    expandable: true
                    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                    onExpand: SettingsState.open("network")
                }

                ControlToggle {
                    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
                    readonly property int connected: adapter
                                                   ? adapter.devices.values.filter(d => d.connected).length
                                                   : 0
                    Layout.fillWidth: true
                    icon: Theme.iconBluetooth
                    label: "Bluetooth"
                    status: !adapter?.enabled ? "Off"
                          : connected > 0 ? connected + " Connected"
                          : "On"
                    active: adapter?.enabled ?? false
                    expandable: true
                    onClicked: if (adapter) adapter.enabled = !adapter.enabled
                    onExpand: SettingsState.open("bluetooth")
                }

                ControlToggle {
                    property bool fake: false

                    Layout.fillWidth: true
                    icon: Theme.iconFocus
                    label: "Focus"
                    status: NotificationService.dnd ? "On" : "Off"
                    active: NotificationService.dnd
                    onClicked: NotificationService.dnd = !NotificationService.dnd
                }

                ControlToggle {
                    Layout.fillWidth: true
                    icon: Theme.iconCaffeine
                    label: "Caffeinated"
                    status: Idle.caffeine ? "On" : "Off"
                    active: Idle.caffeine
                    onClicked: Idle.caffeine = !Idle.caffeine
                }

            }


            ControlSlider {
                label: "Audio"
                value: Audio.volume
                expandable: true
                onMoved: v => Audio.setVolume(v)
                onExpand: SettingsState.open("audio")
            }

            ControlSlider {
                label: "Brightness"
                value: Brightness.value
                onMoved: v => Brightness.set(v)
            }

            ControlPowerProfiles {}
        }
    }

    Rectangle {
        visible: NotificationService.history.count !== 0
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.divider
    }

    ColumnLayout {
        id: notificationCol
        Layout.fillWidth: true
        spacing: Theme.padding

        Repeater {
            model: NotificationService.history

            Rectangle {
                id: notif
                required property int index
                required property int notifId
                required property string summary
                required property string body
                required property string appName
                required property int urgency
                required property string time

                visible: index < 3
                Layout.fillWidth: true
                implicitHeight: notifCol.implicitHeight + Theme.padding * 2
                radius: Theme.radius
                color: "transparent"
                border.width: Theme.borderWidth
                border.color: urgency === NotificationUrgency.Critical ? Theme.error : Theme.borderColorMuted

                ColumnLayout {
                    id: notifCol
                    anchors.fill: parent
                    anchors.margins: Theme.padding
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true

                        StyledText {
                            Layout.fillWidth: true
                            text: notif.summary
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        StyledText {
                            text: notif.time
                            font.pixelSize: Theme.fontSize - 2
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: notif.body
                        font.pixelSize: Theme.fontSize - 2
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
            }

        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.divider
    }

    ControlSessionActions {}
}
