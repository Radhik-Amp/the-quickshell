pragma Singleton

import qs.config
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import QtQuick

// greetd backend for LockContent's loggedOut mode. Mirrors LockScreenState's
// interface (authenticating, authFailed, unlocking, message, prompt,
// promptEcho, authenticate) and adds username and session selection.
// Only the greeter (greeter.qml) uses this; the shell never touches it.
Singleton {
    id: root

    property string username: ""
    // [{ id, name, exec: [argv], desktopNames }]
    property var sessions: []
    property int sessionIndex: 0

    property bool authenticating: false
    property bool authFailed: false
    property bool unlocking: false
    property string message: ""
    // A prompt after the password (e.g. a one-time code); empty otherwise
    property string prompt: ""
    property bool promptEcho: false

    property string pending: ""
    property bool answered: false
    property string savedSession: ""
    property bool sessionsLoaded: false
    property bool stateLoaded: false

    readonly property var session: sessions[sessionIndex] ?? null

    function authenticate(text) {
        if (authenticating || unlocking) return
        authFailed = false

        if (prompt) {
            prompt = ""
            promptEcho = false
            authenticating = true
            Greetd.respond(text)
            return
        }

        if (!Greetd.available) return fail("greetd not available")
        if (!username) return fail("Enter a username")
        if (!session) return fail("No sessions found in /usr/share/wayland-sessions")

        pending = text
        answered = false
        authenticating = true
        message = ""
        Greetd.createSession(username)
    }

    function fail(msg) {
        pending = ""
        prompt = ""
        promptEcho = false
        authenticating = false
        unlocking = false
        message = msg || "Incorrect password"
        authFailed = true
        if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession()
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) {
                // The first secret prompt is the password typed on the card
                if (!echoResponse && !root.answered && root.pending) {
                    const password = root.pending
                    root.pending = ""
                    root.answered = true
                    Greetd.respond(password)
                } else {
                    root.authenticating = false
                    root.promptEcho = echoResponse
                    root.prompt = message.trim() || "Response"
                }
            } else if (message) {
                // Info/error text from PAM; shown if the attempt fails
                root.message = message
            }
        }

        function onAuthFailure(message) { root.fail(message) }
        function onError(error) { root.fail(error) }

        function onReadyToLaunch() {
            root.authenticating = false
            root.save()
            root.unlocking = true
            launchTimer.start()
        }
    }

    // Launch once the card's fade-out (250 ms, LockContent) has finished
    Timer {
        id: launchTimer
        interval: 250
        onTriggered: {
            const s = root.session
            if (!s) return root.fail("No session selected")
            const env = ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=" + s.id]
            if (s.desktopNames) env.push("XDG_CURRENT_DESKTOP=" + s.desktopNames)
            Greetd.launch(s.exec, env)
        }
    }

    // Sessions: Name/Exec/DesktopNames from each wayland-sessions .desktop file
    Process {
        id: sessionQuery
        running: true
        command: ["sh", "-c", "grep -H -E '^(Name|Exec|DesktopNames|NoDisplay|Hidden)=' /usr/share/wayland-sessions/*.desktop"]
        stdout: StdioCollector {
            onStreamFinished: {
                const files = {}
                for (const line of text.split("\n")) {
                    const m = line.match(/^(.*\/([^/]+)\.desktop):(\w+)=(.*)$/)
                    if (!m) continue
                    if (!files[m[1]]) files[m[1]] = { id: m[2] }
                    const entry = files[m[1]]
                    // First occurrence wins: later ones belong to [Desktop Action] groups
                    if (!(m[3] in entry)) entry[m[3]] = m[4].trim()
                }

                const list = []
                for (const path in files) {
                    const f = files[path]
                    if (f.NoDisplay === "true" || f.Hidden === "true" || !f.Exec) continue
                    const exec = f.Exec.split(/\s+/).filter(t => t && !/^%[a-zA-Z]$/.test(t))
                    list.push({
                        id: f.id,
                        name: f.Name || f.id,
                        exec: exec,
                        desktopNames: (f.DesktopNames ?? "").replace(/;+$/, "").replace(/;/g, ":")
                    })
                }
                list.sort((a, b) => a.name.localeCompare(b.name))
                root.sessions = list
                root.sessionsLoaded = true
                root.pickSession()
            }
        }
    }

    // Default: the remembered session, then Mango, then the first one
    function pickSession() {
        if (!sessionsLoaded || !stateLoaded) return
        let i = sessions.findIndex(s => s.id === savedSession)
        if (i === -1) i = sessions.findIndex(s => s.id === "mango")
        sessionIndex = Math.max(0, i)
    }

    // Last user and session, so the next boot only needs a password
    FileView {
        id: stateFile
        path: Env.greeterDir + "/state/last.json"
        printErrors: false
        blockWrites: true
        onLoaded: root.restore(text())
        onLoadFailed: root.restore("")
    }

    function restore(text) {
        try {
            const saved = JSON.parse(text)
            if (!username && saved.user) username = saved.user
            savedSession = saved.session ?? ""
        } catch (e) {}
        stateLoaded = true
        pickSession()
    }

    function save() {
        stateFile.setText(JSON.stringify({ user: username, session: session?.id ?? "" }))
    }

    Component.onCompleted: {
        if (!Greetd.available) {
            message = "greetd not available"
            authFailed = true
        }
    }
}
