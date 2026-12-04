import qs.config
import qs.components

// Shared by the lockscreen and the greeter (see LockContent)
SessionRow {
    // Locked sessions only: the greeter has no session to end
    property bool showLogout: false

    actions: [
        { icon: Theme.iconSuspend, text: "Sleep", command: ["systemctl", "suspend"] },
        { icon: Theme.iconReboot, text: "Restart", command: ["systemctl", "reboot"] },
        // Ends mango; greetd then shows the greeter again
        ...(showLogout ? [{ icon: Theme.iconLogout, text: "Log out", command: ["mmsg", "dispatch", "quit"] }] : [])
    ]
}
