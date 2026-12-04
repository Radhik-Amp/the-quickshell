import qs.config
import qs.components
import qs.services
import qs.modules.mediacenter
import QtQuick
import QtQuick.Layouts

// The lockscreen's media card: art, track and controls for MediaCenterState.player.
// Shell-only (it uses shell services): LockScreen hands it to LockContent as a
// component, and the greeter never loads it.
Rectangle {
    id: root

    readonly property var player: MediaCenterState.player

    implicitWidth: 440
    implicitHeight: content.implicitHeight + Theme.padding * 2
    radius: Theme.radius
    color: Qt.rgba(0, 0, 0, 0.5)
    border.width: Theme.borderWidth
    border.color: Theme.borderColorMuted

    // Mpris only reports position on request
    Timer {
        interval: 1000
        repeat: true
        running: root.visible && (root.player?.isPlaying ?? false)
        onTriggered: root.player?.positionChanged()
    }

    ColumnLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: Theme.padding
        }
        spacing: Theme.spaceSm

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.padding

            MediaArt {
                implicitWidth: 72
                implicitHeight: 72
                source: root.player?.trackArtUrl ?? ""
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle || "Nothing playing"
                    font.pixelSize: 17
                    font.bold: true
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: [root.player?.trackArtist, root.player?.trackAlbum].filter(s => s).join(" — ")
                    color: Theme.textMuted
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    visible: text.length > 0
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                IconButton {
                    implicitWidth: 32
                    implicitHeight: 32
                    enabled: root.player?.canGoPrevious ?? false
                    text: Theme.iconPrevious
                    font.pixelSize: 20
                    onClicked: root.player.previous()
                }

                IconButton {
                    implicitWidth: 40
                    implicitHeight: 40
                    enabled: root.player?.canTogglePlaying ?? false
                    text: root.player?.isPlaying ? Theme.iconPause : Theme.iconPlay
                    font.pixelSize: 28
                    onClicked: root.player.togglePlaying()
                }

                IconButton {
                    implicitWidth: 32
                    implicitHeight: 32
                    enabled: root.player?.canGoNext ?? false
                    text: Theme.iconNext
                    font.pixelSize: 20
                    onClicked: root.player.next()
                }
            }
        }

        MediaSeek {
            Layout.fillWidth: true
            player: root.player
        }
    }
}
