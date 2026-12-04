import qs.config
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
// The lockscreen can also set `ambient` (nobody at the machine: hide the password
// card, show `widgets` under the clock) and listen to `activity` to decide when
// someone is. The greeter sets neither and gets the plain card.

Rectangle {
    id: root

    property string mode: "locked"
    property var auth
    property url wallpaperSource
    // false on extra screens, which only show the backdrop
    property bool showCard: true
    property bool ambient: false
    // Shown under the clock while away and along the bottom otherwise; null for none
    property Component widgets: null

    // Pointer movement, a click or a key press: someone is at the machine
    signal activity()

    readonly property bool loggedOut: mode === "loggedOut"
    // Never hide the card while it holds input or an attempt is running
    readonly property bool away: ambient && pwField.text.length === 0
        && !auth.authenticating && !auth.unlocking
    // Off for the first layout, so the clock and widgets start where they belong
    // instead of sliding there while the widgets load
    property bool animateLayout: false

    Timer {
        interval: 100
        running: true
        onTriggered: root.animateLayout = true
    }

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

    HoverHandler {
        // The surface reports the pointer where it already is when it appears, and Qt
        // repeats that position as the scene changes: only real movement counts
        property point anchor: Qt.point(NaN, NaN)

        onPointChanged: {
            const p = point.position
            const moved = Math.abs(p.x - anchor.x) + Math.abs(p.y - anchor.y)
            if (moved <= 4) return
            if (!isNaN(moved)) root.activity()
            anchor = p
        }
    }
    TapHandler {
        onTapped: root.activity()
    }

    Item {
        id: card
        width: 320
        height: contentColumn.height
        anchors.centerIn: parent
        visible: root.showCard

        property real animOffsetX: 0
        // While away, moves the clock so the clock and widgets are centred together
        // instead of the clock and the (hidden) password card
        readonly property real awayShift: root.away
            ? (height - authSection.y - (widgetLoader.item ? widgetLoader.height : 0)) / 2
            : 0
        property real shiftY: awayShift
        Behavior on shiftY { enabled: root.animateLayout; NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
        transform: Translate { x: card.animOffsetX; y: card.shiftY }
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

            // Everything below the clock. While away it fades out but stays laid out and
            // enabled, so the password field keeps focus and takes the first key press
            ColumnLayout {
                id: authSection
                Layout.fillWidth: true
                spacing: contentColumn.spacing
                opacity: root.away ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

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
                    color: Theme.scrim
                    border.width: 1
                    border.color: showError ? Theme.error : Theme.text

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
                            placeholderTextColor: Theme.placeholder
                            color: Theme.text
                            background: null
                            font.pixelSize: 15
                            verticalAlignment: TextInput.AlignVCenter

                            // Typing counts as presence; the key still goes to the field
                            Keys.onPressed: event => {
                                root.activity()
                                event.accepted = false
                            }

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
                    color: Theme.error
                    font.pixelSize: 13
                    opacity: root.auth.authFailed ? 1 : 0

                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutSine } }
                }

                // Hidden is not inert: keep a stray click from powering off
                LockSessionActions {
                    enabled: !root.away
                    showLogout: !root.loggedOut
                }
            }
        }
    }

    Loader {
        id: widgetLoader
        active: root.widgets !== null && root.showCard
        sourceComponent: root.widgets
        anchors.horizontalCenter: parent.horizontalCenter
        // Away: in the password card's place under the (shifted) clock. Present: along the bottom
        y: root.away ? card.y + card.awayShift + authSection.y : root.height - height - 48
        Behavior on y { enabled: root.animateLayout; NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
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
