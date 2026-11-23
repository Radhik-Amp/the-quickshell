pragma ComponentBehavior: Bound

import qs.config
import qs.components
import qs.services
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

Flickable {
    id: root

    property bool active: false

    clip: true
    contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds

    // Radio row choosing the default sink or source
    component DeviceRow: SettingsRow {
        required property PwNode modelData
        property PwNode current
        property var choose

        Layout.fillWidth: true
        icon: active ? Theme.iconRadioOn : Theme.iconRadioOff
        title: Audio.nodeName(modelData)
        active: modelData === current
        clickable: !active
        onClicked: choose(modelData)
    }

    ColumnLayout {
        id: column
        width: root.width
        spacing: Theme.spaceXs

        SectionLabel { text: "Output" }
        Repeater {
            model: ScriptModel { values: Audio.sinks }
            DeviceRow {
                current: Audio.defaultSink
                choose: n => Audio.setDefaultSink(n)
            }
        }
        VolumeControl {
            Layout.fillWidth: true
            node: Audio.defaultSink
            label: "Volume"
        }

        SectionLabel {
            Layout.topMargin: Theme.spaceSm
            text: "Input"
        }
        Repeater {
            model: ScriptModel { values: Audio.sources }
            DeviceRow {
                current: Audio.defaultSource
                choose: n => Audio.setDefaultSource(n)
            }
        }
        StyledText {
            visible: Audio.sources.length === 0
            text: "No microphones"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSize - 2
        }
        VolumeControl {
            Layout.fillWidth: true
            visible: Audio.defaultSource !== null
            node: Audio.defaultSource
            label: "Microphone"
            icon: Theme.iconMic
            mutedIcon: Theme.iconMicOff
        }

        SectionLabel {
            Layout.topMargin: Theme.spaceSm
            text: "Apps"
        }
        Repeater {
            model: ScriptModel { values: Audio.streams }
            VolumeControl {
                required property PwNode modelData
                Layout.fillWidth: true
                node: modelData
                label: Audio.nodeName(modelData)
                icon: Theme.iconApp
            }
        }
        StyledText {
            visible: Audio.streams.length === 0
            text: "Nothing playing"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSize - 2
        }
    }
}
