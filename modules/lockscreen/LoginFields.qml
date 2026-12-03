import qs.components
import qs.config
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Logged-out mode only: username field and session picker above the password.
ColumnLayout {
    id: root

    property var auth
    readonly property bool wantsFocus: !auth.username
    signal advance()

    spacing: 4

    function focusUsername() { userField.forceActiveFocus() }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 50
        radius: 5
        color: Qt.rgba(0, 0, 0, 0.5)
        border.width: 1
        border.color: "white"

        TextField {
            id: userField
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            text: root.auth.username
            enabled: !root.auth.authenticating && !root.auth.unlocking && !root.auth.prompt
            placeholderText: "Username"
            placeholderTextColor: Qt.rgba(1, 1, 1, 0.4)
            color: "#ffffff"
            background: null
            font.pixelSize: 15
            verticalAlignment: TextInput.AlignVCenter

            onTextEdited: root.auth.username = text.trim()
            onAccepted: if (text.trim()) root.advance()
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        visible: root.auth.sessions.length > 1
        spacing: Theme.spaceSm

        function step(delta) {
            const n = root.auth.sessions.length
            root.auth.sessionIndex = (root.auth.sessionIndex + delta + n) % n
        }

        IconButton {
            text: "\u{F0141}"
            onClicked: parent.step(-1)
        }

        StyledText {
            Layout.minimumWidth: 120
            horizontalAlignment: Text.AlignHCenter
            text: root.auth.sessions[root.auth.sessionIndex]?.name ?? ""
            color: Qt.rgba(1, 1, 1, 0.75)
            font.pixelSize: 14
        }

        IconButton {
            text: "\u{F0142}"
            onClicked: parent.step(1)
        }
    }

    Item { Layout.preferredHeight: 4 }
}
