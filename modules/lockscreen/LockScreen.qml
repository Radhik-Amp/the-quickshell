import qs.services
import Quickshell
import Quickshell.Wayland
import QtQuick

WlSessionLock {
    id: lock

    locked: LockScreenState.locked

    Component.onCompleted: Wallpaper.refresh()

    onLockedChanged: {
        if (locked) Wallpaper.refresh()
        if (LockScreenState.locked !== locked) {
            LockScreenState.locked = locked
        }
    }

    onSecureChanged: {
        if (secure && LockScreenState.suspendPending) {
            LockScreenState.suspendPending = false
            Quickshell.execDetached(["systemctl", "suspend"])
        }
    }

    WlSessionLockSurface {
        id: surface
        color: "black"

        readonly property bool isMain: {
            const main = Quickshell.screens.find(s => s.name === Mango.monitor) ?? Quickshell.screens[0]
            return surface.screen?.name === main?.name
        }

        LockContent {
            anchors.fill: parent
            mode: "locked"
            auth: LockScreenState
            ambient: !LockScreenState.present && !!MediaCenterState.player
            widgets: surface.isMain && MediaCenterState.player ? lockMedia : null
            wallpaperSource: {
                const path = Wallpaper.currentPaths[surface.screen?.name]
                return path ? "file://" + encodeURI(path) : ""
            }

            onActivity: LockScreenState.notePresence()

            Component {
                id: lockMedia
                LockMedia {}
            }
        }
    }
}
