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
                { label: Theme.iconLockScreen, command: ["qs", "ipc", "call", "lockscreen", "lock"] },
                { label: Theme.iconSuspend, command: ["qs", "ipc", "call", "lockscreen", "lockAndSuspend"] },
                { label: Theme.iconReboot, command: ["systemctl", "reboot"] },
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
            label: Theme.iconPowerOff
            command: ["systemctl", "poweroff"]
            holdDuration: 3000
            Layout.preferredWidth: 150
        }

    }

    
}

