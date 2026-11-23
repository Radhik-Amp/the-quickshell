pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root
    property bool connected: false
    // Wired devices: [{ device, state, connection }]
    property var devices: []

    function setConnected(device: string, on: bool): void {
        Quickshell.execDetached(["nmcli", "device", on ? "connect" : "disconnect", device])
    }

    Process {
        id: check
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device"]
        stdout: StdioCollector {
            onStreamFinished: {
                const wired = []
                for (const line of text.split("\n")) {
                    // nmcli -t escapes literal colons in values as "\:"
                    const f = line.replace(/\\:/g, "\u0001").split(":").map(s => s.replace(/\u0001/g, ":"))
                    if (f[1] === "ethernet")
                        wired.push({ device: f[0], state: f[2], connection: f[3] ?? "" })
                }
                root.devices = wired
                root.connected = wired.some(d => d.state === "connected")
            }
        }
    }
    Process {
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser { onRead: recheck.restart() }
    }

    Timer {
        id: recheck
        interval: 300
        onTriggered: check.running = true
    }

    Component.onCompleted: check.running = true
}
