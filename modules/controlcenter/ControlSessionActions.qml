import qs.config
import qs.components

SessionRow {
    actions: [
        { icon: Theme.iconLockScreen, text: "Lock", command: ["qs", "ipc", "call", "lockscreen", "lock"] },
        { icon: Theme.iconSuspend, text: "Sleep", command: ["qs", "ipc", "call", "lockscreen", "lockAndSuspend"] },
        { icon: Theme.iconReboot, text: "Restart", command: ["systemctl", "reboot"] },
        // Ends mango; greetd then shows the greeter again
        { icon: Theme.iconLogout, text: "Log out", command: ["mmsg", "dispatch", "quit"] }
    ]
}
