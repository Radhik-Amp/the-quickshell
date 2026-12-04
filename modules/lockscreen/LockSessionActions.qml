import qs.components
import qs.config
import QtQuick
import QtQuick.Layouts


RowLayout {
    id: root
    spacing: Theme.padding
    Layout.fillWidth: true
    property int gap: 200
    property bool showLogout: false

    RowLayout {
        id: left
        spacing: parent.spacing

        Repeater {
            model: [
                { label: Theme.iconSuspend, command: ["systemctl", "suspend"] },
                { label: Theme.iconReboot, command: ["systemctl", "reboot"] },
                // Ends mango; greetd then shows the greeter again
                ...(root.showLogout ? [{ label: Theme.iconLogout, command: ["mmsg", "dispatch", "quit"] }] : []),
                { label: Theme.iconPowerOff, command: ["systemctl", "poweroff"] }
            ]
        
            SessionButton {
                required property var modelData
                Layout.fillWidth: true
                label: modelData.label
                command: modelData.command
            }
        }
    }
}
