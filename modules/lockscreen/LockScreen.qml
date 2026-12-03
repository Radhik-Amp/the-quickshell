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

        LockContent {
            anchors.fill: parent
            mode: "locked"
            auth: LockScreenState
            wallpaperSource: {
                const path = Wallpaper.currentPaths[surface.screen?.name]
                return path ? "file://" + encodeURI(path) : ""
            }
        }
    }
}
