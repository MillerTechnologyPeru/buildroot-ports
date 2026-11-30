# Start GNOME Keyring for the graphical session on the first VT. Sourced by
# /etc/profile at login, and named to sort before sway.sh, which execs the
# session: the variables exported here are inherited by every session the
# images launch.
#
# GNOME starts the keyring itself, on the bus dbus-run-session gives it, so
# this stands down there. Every other session runs without a session bus,
# which the Secret Service lives on, so one is started here first.
#
# The images log in without a password, so there is none to unlock the
# login keyring with: it is created, and unlocked, with an empty one.
if [ "$(tty)" = "/dev/tty1" ] && [ -z "${WAYLAND_DISPLAY}${DISPLAY}" ] && \
   [ -z "${SESSION_LAUNCHED:-}" ] && [ -z "${GNOME_KEYRING_CONTROL:-}" ] && \
   [ -x /usr/bin/gnome-keyring-daemon ] && [ ! -x /usr/bin/gnome-session ]; then
	XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/xdg-$(id -u)}"
	export XDG_RUNTIME_DIR
	mkdir -p "${XDG_RUNTIME_DIR}"
	chmod 0700 "${XDG_RUNTIME_DIR}"

	if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null 2>&1; then
		eval "$(dbus-launch --sh-syntax)"
	fi

	if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
		eval "$(printf '' | /usr/bin/gnome-keyring-daemon --unlock --components=pkcs11,secrets 2>/dev/null)"
		eval "$(/usr/bin/gnome-keyring-daemon --start --components=pkcs11,secrets 2>/dev/null)"
		export GNOME_KEYRING_CONTROL
	fi
fi
