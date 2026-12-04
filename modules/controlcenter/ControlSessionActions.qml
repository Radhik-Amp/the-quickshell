import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    spacing: Theme.padding
    Layout.fillWidth: true
    property int gap: 200

    RowLayout {
        id: left
        spacing: parent.spacing

        Repeater {
            model: [
                { label: "\u{F023}", command: ["qs", "ipc", "call", "lockscreen", "lock"] },   
                { label: "\u{F0904}", command: ["qs", "ipc", "call", "lockscreen", "lockAndSuspend" ] },   
                { label: "\u{F021}", command: ["systemctl", "reboot"] },
                // Ends mango; greetd then shows the greeter again
                { label: Theme.iconLogout, command: ["mmsg", "dispatch", "quit"] }
            ]
        
            SessionButton {
                required property var modelData
                Layout.fillWidth: true
                label: modelData.label
                command: modelData.command
            }
        }

        Item { Layout.preferredWidth: root.gap }

        SessionButton {
            label: "\u{F011}"
            command: ["systemctl", "poweroff"]
            holdDuration: 3000
            Layout.preferredWidth: 150
        }

    }

    
}

