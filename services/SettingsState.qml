pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Whether the settings window exists, and the page it shows (an id from SettingsWindow.pages)
    property bool shown: false
    property string page: "network"

    function open(page: string): void {
        if (page) root.page = page
        root.shown = true
        Panels.close()
    }

    function close(): void { root.shown = false }

    function toggle(page: string): void {
        if (root.shown && (!page || page === root.page)) close()
        else open(page)
    }

    IpcHandler {
        target: "settings"
        function open(page: string): void { root.open(page) }
        function toggle(page: string): void { root.toggle(page) }
        function close(): void { root.close() }
    }
}
