#!/bin/sh
# Install the Voyager greeter for greetd. Run with sudo from your own account:
#
#   sudo greeter/install.sh
#
# Safe to re-run after pulling updates (it refreshes the installed copy).
# It does not switch display managers; it prints the commands for that at the end.
set -eu

[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
USER_NAME=${SUDO_USER:-}
[ -n "$USER_NAME" ] && [ "$USER_NAME" != root ] || { echo "run with sudo from your own account, not as root" >&2; exit 1; }

REPO=$(cd "$(dirname "$0")/.." && pwd)
DEST=/usr/local/share/voyager-greeter
DATA=/var/lib/voyager-greeter
USER_HOME=$(getent passwd "$USER_NAME" | cut -d: -f6)
USER_UID=$(id -u "$USER_NAME")

# 1. Packages
command -v greetd >/dev/null && command -v cage >/dev/null || dnf install -y greetd cage

GREETER=$(getent passwd greetd >/dev/null && echo greetd || echo greeter)
getent passwd "$GREETER" >/dev/null || { echo "no greetd/greeter user found; is greetd installed?" >&2; exit 1; }

# 2. Config copy the greeter user can read (it can't see ~/.config)
rm -rf "$DEST"
install -d -m 755 "$DEST"
cp -rL "$REPO/greeter.qml" "$REPO/components" "$REPO/config" "$REPO/modules" "$REPO/services" "$DEST/"
install -m 755 "$REPO/greeter/launch.sh" "$DEST/launch.sh"
REV=$(runuser -u "$USER_NAME" -- git -C "$REPO" rev-parse --short HEAD 2>/dev/null || echo unknown)
echo "$REV" > "$DEST/REVISION"
chmod -R a+rX "$DEST"

# 3. Font, system-wide
FONT_SRC="$USER_HOME/.local/share/fonts/blexmono-nerd-font"
if [ -d "$FONT_SRC" ]; then
    install -d -m 755 /usr/local/share/fonts
    rm -rf /usr/local/share/fonts/blexmono-nerd-font
    cp -rL "$FONT_SRC" /usr/local/share/fonts/
    chmod -R a+rX /usr/local/share/fonts/blexmono-nerd-font
    fc-cache -f /usr/local/share/fonts >/dev/null
else
    echo "note: $FONT_SRC not found; install your VOYAGER_FONT system-wide so the greeter can use it"
fi

# 4. Shared data: the wallpaper the shell mirrors, and the greeter's own state
install -d -m 755 "$DATA"
[ -f "$DATA/wallpaper" ] || install -m 644 /dev/null "$DATA/wallpaper"
chown "$USER_NAME" "$DATA/wallpaper"
chmod 644 "$DATA/wallpaper"
install -d -m 700 -o "$GREETER" -g "$GREETER" "$DATA/state"

# Seed the wallpaper now (best effort); the shell keeps it in sync afterwards
CURRENT=$(runuser -u "$USER_NAME" -- env XDG_RUNTIME_DIR="/run/user/$USER_UID" \
    WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}" awww query 2>/dev/null \
    | sed -n 's/.*image: //p' | head -n1) || true
if [ -n "$CURRENT" ] && [ -f "$CURRENT" ]; then
    cp --no-preserve=all -- "$CURRENT" "$DATA/wallpaper"
else
    echo "note: couldn't read the current wallpaper; set one (or restart qs) to sync it"
fi

# 5. greetd config
CONF=/etc/greetd/config.toml
install -d -m 755 /etc/greetd
[ -f "$CONF" ] && cp "$CONF" "$CONF.bak.$(date +%Y%m%d%H%M%S)"
cat > "$CONF" <<EOF
# Written by $DEST's greeter/install.sh
[terminal]
vt = 1

[default_session]
command = "$DEST/launch.sh"
user = "$GREETER"
EOF

cat <<EOF

Installed revision $REV to $DEST (greeter user: $GREETER).
Check later with: cat $DEST/REVISION

To switch from your current display manager (check with: systemctl status display-manager):
  sudo systemctl disable sddm && sudo systemctl enable greetd && reboot

To go back:
  sudo systemctl disable greetd && sudo systemctl enable sddm && reboot

If the greeter doesn't come up, switch to a TTY (Ctrl+Alt+F2), log in and
check: journalctl -b -u greetd and journalctl -b -t voyager-greeter
EOF
