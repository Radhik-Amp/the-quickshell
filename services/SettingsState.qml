pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Visible tab of the settings panel: "network", "bluetooth" or "audio"
    property string tab: "network"

    function open(tab: string): void {
        if (tab) root.tab = tab
        Panels.open("settings")
    }

    IpcHandler {
        target: "settings"
        function open(tab: string): void { root.open(tab) }
    }
}
