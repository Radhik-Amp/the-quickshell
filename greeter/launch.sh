#!/bin/sh
# greetd's default_session command (installed next to greeter.qml by install.sh).
#
# greetd gives the greeter tty1 as stdin/stdout. Between the greeter quitting and
# the session's compositor taking over, that text console shows, so keep it blank:
# clear it and hide the cursor, and send cage/qs output to the journal instead
# (journalctl -t voyager-greeter).
DIR=$(dirname "$(readlink -f "$0")")

blank() { printf '\033[2J\033[H\033[?25l'; }

blank
QT_WAYLAND_DISABLE_WINDOWDECORATION=1 \
    systemd-cat -t voyager-greeter \
    cage -s -d -- qs -p "$DIR/greeter.qml"
status=$?
blank
exit $status
