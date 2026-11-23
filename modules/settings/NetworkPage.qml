pragma ComponentBehavior: Bound

import qs.config
import qs.components
import qs.services
import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    // True while this page is on screen; scanning only runs then
    property bool active: false
    // SSID the password bar is open for
    property string passwordFor: ""

    spacing: Theme.spaceSm
    onActiveChanged: if (!active) passwordFor = ""
    // The Binding leaves the scanner as it was when the window closes and the page goes away
    Component.onDestruction: if (Wifi.device) Wifi.device.scannerEnabled = false

    Binding {
        target: Wifi.device
        property: "scannerEnabled"
        value: root.active && Networking.wifiEnabled
        when: Wifi.device !== null
        restoreMode: Binding.RestoreNone
    }

    function connect(network): void {
        if (network.known || !Wifi.isSecured(network)) {
            network.connect()
            return
        }
        passwordFor = network.name
        password.text = ""
        password.forceActiveFocus()
    }

    function submitPassword(): void {
        if (password.text === "") return
        Wifi.connectWithPassword(passwordFor, password.text)
        password.text = ""
        passwordFor = ""
    }

    SettingsSwitch {
        Layout.fillWidth: true
        label: "Wi-Fi"
        status: !Wifi.device ? "No wireless device"
              : !Networking.wifiHardwareEnabled ? "Blocked by hardware switch"
              : !Networking.wifiEnabled ? "Off"
              : Wifi.activeNetwork ? "Connected to " + Wifi.activeNetwork.name
              : Wifi.sortedNetworks.length === 0 ? "Searching…"
              : "Not connected"
        checked: Networking.wifiEnabled
        onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: list
            anchors.fill: parent
            visible: Networking.wifiEnabled
            clip: true
            spacing: Theme.spaceXs
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: Wifi.sortedNetworks }

            delegate: SettingsRow {
                id: row
                required property var modelData
                readonly property bool secured: Wifi.isSecured(modelData)
                readonly property int bars: Math.max(0, Math.min(4, Math.ceil(Wifi.strength(modelData) * 4)))
                readonly property bool connecting: modelData.stateChanging || Wifi.connectingSsid === modelData.name
                readonly property bool failed: Wifi.errorSsid === modelData.name

                width: ListView.view.width
                icon: (secured ? Theme.iconWifiStrengthLock : Theme.iconWifiStrength)[bars]
                title: modelData.name
                subtitle: connecting ? "Connecting…"
                        : modelData.connected ? "Connected"
                        : failed ? Wifi.lastError
                        : modelData.known ? "Saved"
                        : secured ? "Secured" : "Open"
                active: modelData.connected
                busy: connecting
                clickable: !modelData.connected && !connecting
                onClicked: root.connect(modelData)

                IconButton {
                    visible: row.modelData.connected
                    text: Theme.iconClose
                    onClicked: row.modelData.disconnect()
                }
                IconButton {
                    visible: row.modelData.known
                    text: Theme.iconTrash
                    onClicked: row.modelData.forget()
                }
            }
        }

        StyledText {
            anchors.centerIn: parent
            visible: !Networking.wifiEnabled || list.count === 0
            text: !Networking.wifiEnabled ? "Wi-Fi is off" : "No networks found"
            color: Theme.textMuted
        }
    }

    // Password for a new secured network
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 36
        visible: root.passwordFor !== ""
        radius: Theme.radius
        color: Theme.background
        border.width: Theme.borderWidth
        border.color: password.activeFocus ? Theme.borderColor : Theme.borderColorMuted

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.spaceSm
            anchors.rightMargin: Theme.spaceXs
            spacing: Theme.spaceSm

            GlyphText {
                text: Theme.iconLock
                color: Theme.textMuted
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextInput {
                    id: password
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    echoMode: reveal.checked ? TextInput.Normal : TextInput.Password
                    selectByMouse: true
                    onAccepted: root.submitPassword()
                    Keys.onEscapePressed: root.passwordFor = ""
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === ""
                    text: "Password for " + root.passwordFor
                    color: Theme.textMuted
                    width: parent.width
                    elide: Text.ElideRight
                }
            }

            IconButton {
                id: reveal
                property bool checked: false
                text: checked ? Theme.iconEyeOff : Theme.iconEye
                textColor: checked ? Theme.text : Theme.textMuted
                onClicked: checked = !checked
            }
            IconButton {
                text: Theme.iconCheck
                enabled: password.text !== ""
                onClicked: root.submitPassword()
            }
            IconButton {
                text: Theme.iconClose
                onClicked: root.passwordFor = ""
            }
        }
    }

    SectionLabel {
        visible: Ethernet.devices.length > 0
        text: "Ethernet"
    }

    Repeater {
        model: Ethernet.devices

        SettingsRow {
            id: wired
            required property var modelData
            readonly property bool connected: modelData.state === "connected"

            Layout.fillWidth: true
            icon: Theme.iconEthernet
            title: modelData.connection || modelData.device
            subtitle: modelData.device + " · " + modelData.state
            active: connected
            clickable: !connected
            onClicked: Ethernet.setConnected(modelData.device, true)

            IconButton {
                visible: wired.connected
                text: Theme.iconClose
                onClicked: Ethernet.setConnected(wired.modelData.device, false)
            }
        }
    }
}
