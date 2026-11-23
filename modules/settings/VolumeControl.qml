import qs.config
import qs.components
import qs.services
import qs.modules.controlcenter
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    // Mute button and segmented volume slider for one PipeWire node.

    property PwNode node
    property string label
    property string icon: Theme.iconVolumeHigh
    property string mutedIcon: Theme.iconVolumeMuted

    readonly property bool muted: node?.audio?.muted ?? false

    spacing: Theme.spaceSm
    enabled: node?.ready ?? false

    IconButton {
        Layout.alignment: Qt.AlignBottom
        implicitWidth: 30
        implicitHeight: 30
        text: root.muted ? root.mutedIcon : root.icon
        font.pixelSize: Theme.fontSize + 2
        textColor: root.muted ? Theme.textMuted : Theme.text
        onClicked: Audio.toggleNodeMute(root.node)
    }

    ControlSlider {
        Layout.fillWidth: true
        label: root.label
        value: Audio.nodeVolume(root.node)
        opacity: root.muted ? 0.5 : 1
        onMoved: v => Audio.setNodeVolume(root.node, v)
    }
}
