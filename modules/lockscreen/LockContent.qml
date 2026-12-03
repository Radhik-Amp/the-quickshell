import qs.components
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// The lock/login screen shared by the lockscreen and the greeter.
//
// mode "locked":    the session is locked, `auth` is LockScreenState (PAM)
// mode "loggedOut": the greeter, `auth` is GreeterState (greetd)
//
// `auth` must provide: authenticating, authFailed, unlocking, message, prompt,
// promptEcho and authenticate(text). In loggedOut mode it also provides
// username, sessions and sessionIndex (see LoginFields).
//
// Don't reference shell-only singletons (Wallpaper, LockScreenState, ...) here:
// the greeter loads this file too, as a different user with none of them.
Rectangle {
    id: root

    property string mode: "locked"
    property var auth
    property url wallpaperSource
    // false on extra screens, which only show the backdrop
    property bool showCard: true

    readonly property bool loggedOut: mode === "loggedOut"

    color: "#000000"

    property bool shown: false
    readonly property bool visibleState: shown && !auth.unlocking

    opacity: visibleState ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    function focusInput() {
        if (!showCard) return
        if (loginLoader.item && loginLoader.item.wantsFocus) loginLoader.item.focusUsername()
        else pwField.forceActiveFocus()
    }

    LockBackdrop {
        anchors.fill: parent
        source: root.wallpaperSource
    }

    Item {
        id: card
        width: 320
        height: contentColumn.height
        anchors.centerIn: parent
        visible: root.showCard

        property real animOffsetX: 0
        transform: Translate { x: card.animOffsetX }
        scale: root.visibleState ? 1.0 : 0.92

        Behavior on scale {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }

        SequentialAnimation {
            id: shakeAnime
            loops: 1
            NumberAnimation { target: card; property: "animOffsetX"; to: -12; duration: 50; easing.type: Easing.OutQuad }
            NumberAnimation { target: card; property: "animOffsetX"; to: 12; duration: 50; easing.type: Easing.OutQuad }
            NumberAnimation { target: card; property: "animOffsetX"; to: -8; duration: 50; easing.type: Easing.OutQuad }
            NumberAnimation { target: card; property: "animOffsetX"; to: 8; duration: 50; easing.type: Easing.OutQuad }
            NumberAnimation { target: card; property: "animOffsetX"; to: 0; duration: 50; easing.type: Easing.OutQuad }
        }

        ColumnLayout {
            id: contentColumn
            width: parent.width
            spacing: 4

            StyledText {
                id: clockText
                Layout.alignment: Qt.AlignHCenter

                property date currentTime: new Date()

                text: Qt.formatTime(currentTime, "hh:mm")
                font.pixelSize: 80
                font.bold: true

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clockText.currentTime = new Date()
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDate(clockText.currentTime, "dddd, MMMM d")
                color: Qt.rgba(1, 1, 1, 0.75)
            }

            Item { Layout.preferredHeight: 12 }

            // Identity: username and session pickers when logged out. The
            // locked mode has nothing here yet (room for an avatar/name).
            Loader {
                id: loginLoader
                Layout.fillWidth: true
                active: root.loggedOut
                visible: active
                sourceComponent: LoginFields {
                    auth: root.auth
                    onAdvance: pwField.forceActiveFocus()
                }
            }

            Rectangle {
                id: fieldWrap
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                radius: 5
                color: Qt.rgba(0, 0, 0, 0.5)
                border.width: 1
                border.color: showError ? "#E05252" : "white"

                property bool showError: false

                Behavior on border.color { ColorAnimation { duration: 200 } }

                Timer {
                    id: borderReset
                    interval: 350
                    onTriggered: fieldWrap.showError = false
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    TextField {
                        id: pwField
                        Layout.fillWidth: true
                        echoMode: root.auth.promptEcho ? TextInput.Normal : TextInput.Password
                        enabled: !root.auth.authenticating && !root.auth.unlocking
                        placeholderText: root.auth.authenticating ? "Verifying..." : (root.auth.prompt || "Enter Password")
                        placeholderTextColor: Qt.rgba(1, 1, 1, 0.4)
                        color: "#ffffff"
                        background: null
                        font.pixelSize: 15
                        verticalAlignment: TextInput.AlignVCenter

                        onAccepted: {
                            if (text.length > 0)
                                root.auth.authenticate(text)
                        }
                    }

                    BusyIndicator {
                        running: root.auth.authenticating
                        padding: 0
                        implicitWidth: 18
                        implicitHeight: 18
                        palette.text: "white"
                    }
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: card.width
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                text: root.auth.message
                color: "#E05252"
                font.pixelSize: 13
                opacity: root.auth.authFailed ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutSine } }
            }

            LockSessionActions {}
        }
    }

    Connections {
        target: root.auth
        function onAuthFailedChanged() {
            if (root.auth.authFailed) {
                shakeAnime.start()
                fieldWrap.showError = true
                borderReset.restart()
                pwField.text = ""
                root.focusInput()
            }
        }
        // A follow-up prompt (e.g. a one-time code) reuses the field
        function onPromptChanged() {
            pwField.text = ""
            if (root.auth.prompt) pwField.forceActiveFocus()
        }
    }

    Component.onCompleted: {
        shown = true
        focusInput()
    }
}
