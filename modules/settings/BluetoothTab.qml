pragma ComponentBehavior: Bound

import qs.config
import qs.components
import Quickshell
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property bool active: false

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false
    readonly property var devices: adapter?.devices.values ?? []
    readonly property var connected: devices.filter(d => d.connected)
        .sort((a, b) => a.name.localeCompare(b.name))
    // Paired before but not connected right now
    readonly property var known: devices.filter(d => (d.paired || d.bonded) && !d.connected)
        .sort((a, b) => a.name.localeCompare(b.name))
    // Never paired; skips anonymous beacons that advertise no name
    readonly property var available: devices.filter(d => !d.paired && !d.bonded && !d.connected && d.deviceName !== "")
        .sort((a, b) => a.name.localeCompare(b.name))

    property BluetoothDevice pendingConnect: null

    spacing: Theme.spaceSm

    function syncDiscovery(): void {
        const want = active && powered
        if (adapter && adapter.discovering !== want) adapter.discovering = want
    }
    onActiveChanged: syncDiscovery()
    onPoweredChanged: syncDiscovery()

    Connections {
        target: root.pendingConnect
        function onPairedChanged(): void {
            const d = root.pendingConnect
            if (!d?.paired) return
            root.pendingConnect = null
            d.trusted = true
            d.connect()
        }
        function onPairingChanged(): void {
            if (!root.pendingConnect?.pairing && !root.pendingConnect?.paired) root.pendingConnect = null
        }
    }

    function deviceIcon(d): string {
        const i = d?.icon ?? ""
        if (i.includes("headset") || i.includes("headphone")) return Theme.iconHeadphones
        if (i.startsWith("audio")) return Theme.iconSpeaker
        if (i.includes("mouse")) return Theme.iconMouse
        if (i.includes("keyboard")) return Theme.iconKeyboard
        if (i.includes("gaming")) return Theme.iconGamepad
        if (i.includes("phone")) return Theme.iconPhone
        if (i.includes("computer")) return Theme.iconLaptop
        return d?.connected ? Theme.iconBluetoothConnected : Theme.iconBluetooth
    }

    function battery(d): string {
        if (!d?.batteryAvailable) return ""
        const b = d.battery > 1 ? d.battery : d.battery * 100
        return Math.round(b) + "%"
    }

    function activate(d): void {
        if (d.connected) d.disconnect()
        else if (d.paired || d.bonded) d.connect()
        else {
            pendingConnect = d
            d.pair()
        }
    }

    SettingsSwitch {
        Layout.fillWidth: true
        label: "Bluetooth"
        status: !root.adapter ? "No adapter"
              : root.adapter.state === BluetoothAdapterState.Blocked ? "Blocked by rfkill"
              : !root.powered ? "Off"
              : root.adapter.discovering ? "Scanning for devices…"
              : "On"
        checked: root.powered
        onToggled: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
    }

    component DeviceRow: SettingsRow {
        id: row
        required property BluetoothDevice modelData
        readonly property bool paired: (modelData?.paired || modelData?.bonded) ?? false
        readonly property bool transitioning: (modelData?.pairing
            || modelData?.state === BluetoothDeviceState.Connecting
            || modelData?.state === BluetoothDeviceState.Disconnecting) ?? false

        Layout.fillWidth: true
        icon: root.deviceIcon(modelData)
        title: modelData?.name ?? ""
        subtitle: {
            const d = modelData
            if (!d) return ""
            const status = d.pairing ? "Pairing…"
                : d.state === BluetoothDeviceState.Connecting ? "Connecting…"
                : d.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                : d.connected ? "Connected"
                : paired ? "Not connected"
                : ""
            return [status, root.battery(d)].filter(s => s !== "").join(" · ")
        }
        active: modelData?.connected ?? false
        busy: transitioning
        clickable: !transitioning && modelData !== null
        onClicked: root.activate(modelData)

        IconButton {
            visible: row.modelData?.pairing ?? false
            text: Theme.iconClose
            onClicked: row.modelData?.cancelPair()
        }
        IconButton {
            visible: row.paired && !row.transitioning
            text: Theme.iconTrash
            onClicked: row.modelData?.forget()
        }
    }

    Flickable {
        id: flick
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.powered
        clip: true
        contentHeight: deviceColumn.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: deviceColumn
            width: flick.width
            spacing: Theme.spaceXs

            SectionLabel {
                visible: root.connected.length > 0
                text: "Connected"
            }
            Repeater {
                model: ScriptModel { values: root.connected }
                DeviceRow {}
            }

            SectionLabel {
                visible: root.known.length > 0
                text: "Known devices"
            }
            Repeater {
                model: ScriptModel { values: root.known }
                DeviceRow {}
            }

            SectionLabel {
                text: "Available"
            }
            Repeater {
                model: ScriptModel { values: root.available }
                DeviceRow {}
            }
            StyledText {
                visible: root.available.length === 0
                text: root.adapter?.discovering ? "Searching…" : "No devices found"
                color: Theme.textMuted
                font.pixelSize: Theme.fontSize - 2
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: !root.powered
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Bluetooth is off"
        color: Theme.textMuted
    }
}
