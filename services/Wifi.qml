pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: device?.networks.values ?? []
    readonly property var activeNetwork: networks.find(n => n.connected) ?? null

    // Connected first, then saved, then strongest signal
    readonly property var sortedNetworks: networks.filter(n => n.name !== "").sort((a, b) =>
        (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))

    // Signal strength as 0..1 (the backend reports a fraction, guard against a percentage)
    function strength(network): real {
        const s = network?.signalStrength ?? 0
        return s > 1 ? s / 100 : s
    }

    function isSecured(network): bool {
        const s = network?.security
        return s !== undefined && s !== WifiSecurityType.Open && s !== WifiSecurityType.Unknown
    }

    // SSID of the network a password connect is running for, and the last failure message
    property string connectingSsid: ""
    property string lastError: ""
    property string errorSsid: ""

    // Saved and open networks connect through the backend; new secured networks need a
    // password, which the backend in this Quickshell version can't take, so they go through nmcli
    function connectWithPassword(ssid: string, password: string): void {
        if (connectProc.running) return
        root.lastError = ""
        root.errorSsid = ""
        root.connectingSsid = ssid
        connectProc.command = ["nmcli", "device", "wifi", "connect", ssid, "password", password]
        connectProc.running = true
    }

    Process {
        id: connectProc
        stderr: StdioCollector { id: connectErr }
        onExited: code => {
            if (code !== 0) {
                root.errorSsid = root.connectingSsid
                root.lastError = connectErr.text.trim().replace(/^Error:\s*/, "") || "Connection failed"
            }
            root.connectingSsid = ""
        }
    }
}
