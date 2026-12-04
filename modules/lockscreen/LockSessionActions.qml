import qs.components
import qs.config
import QtQuick
import QtQuick.Layouts


RowLayout {
    id: root
    spacing: Theme.padding
    Layout.fillWidth: true
    property int gap: 200
    // Locked sessions only: the greeter has no session to end
    property bool showLogout: false

    RowLayout {
        id: left
        spacing: parent.spacing

        Repeater {
            model: [
                { label: "\u{F0904}", command: ["systemctl", "suspend"] },
                { label: "\u{F021}", command: ["systemctl", "reboot"] },
                // Ends mango; greetd then shows the greeter again
                ...(root.showLogout ? [{ label: Theme.iconLogout, command: ["mmsg", "dispatch", "quit"] }] : []),
                { label: "\u{F011}", command: ["systemctl", "poweroff" ] }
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
