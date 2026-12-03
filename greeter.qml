//@ pragma Env QT_WAYLAND_DISABLE_WINDOWDECORATION=1

// greetd greeter: `qs -p <this file>`, run under cage by greetd
// (see greeter/install.sh). Uses the lockscreen's UI in loggedOut mode.
//
// A plain toplevel rather than a layer surface: cage fullscreens it on its own,
// and outside greetd it opens as a normal window for testing (Escape quits).
// The pragma above stops Qt drawing its own title bar, which cage would show.
import qs.modules.lockscreen
import qs.services
import qs.config
import Quickshell
import Quickshell.Services.Greetd
import QtQuick

ShellRoot {
    FloatingWindow {
        id: win
        title: "Voyager Greeter"
        color: "black"
        implicitWidth: 1280
        implicitHeight: 800

        LockContent {
            anchors.fill: parent
            mode: "loggedOut"
            auth: GreeterState
            wallpaperSource: "file://" + Env.greeterDir + "/wallpaper"
        }

        Shortcut {
            sequence: "Escape"
            enabled: !Greetd.available
            onActivated: Qt.quit()
        }
    }
}
