pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property PwNode defaultSink: Pipewire.defaultAudioSink
    readonly property int volume: Math.round(100 * (defaultSink?.audio?.volume ?? 0))
    readonly property bool muted: defaultSink?.audio?.muted ?? false

    readonly property PwNode defaultSource: Pipewire.defaultAudioSource
    readonly property int sourceVolume: Math.round(100 * (defaultSource?.audio?.volume ?? 0))
    readonly property bool sourceMuted: defaultSource?.audio?.muted ?? false

    readonly property var nodes: Pipewire.nodes.values
    readonly property var sinks: nodes.filter(n => n.audio && !n.isStream && n.isSink)
    readonly property var sources: nodes.filter(n => n.audio && !n.isStream && !n.isSink)
    // Apps playing audio
    readonly property var streams: nodes.filter(n => n.type === PwNodeType.AudioOutStream)

    PwObjectTracker {
        objects: [root.defaultSink, root.defaultSource, ...root.streams]
    }

    function nodeName(node): string {
        if (!node) return ""
        const p = node.properties ?? {}
        return node.isStream
            ? (p["application.name"] || node.description || node.name)
            : (node.description || node.nickname || node.name)
    }

    function setDefaultSink(node): void { Pipewire.preferredDefaultAudioSink = node }
    function setDefaultSource(node): void { Pipewire.preferredDefaultAudioSource = node }

    // Volume in percent, 0-100
    function nodeVolume(node): int { return Math.round(100 * (node?.audio?.volume ?? 0)) }

    function setNodeVolume(node, v): void {
        if (!node?.ready) return
        node.audio.volume = Math.max(0, Math.min(1, v / 100))
    }

    function toggleNodeMute(node): void {
        if (!node?.ready) return
        node.audio.muted = !node.audio.muted
    }

    function toggleMute() { toggleNodeMute(defaultSink) }
    function setVolume(v) { setNodeVolume(defaultSink, v) }

    function changeVolume(number) {
        if (!defaultSink?.ready) return
        setNodeVolume(defaultSink, defaultSink.audio.volume * 100 + number)
    }
}
