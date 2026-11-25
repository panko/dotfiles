#!/bin/sh
# Copy stdin to the system clipboard.
# Tries Termux -> Wayland -> X11 -> macOS, in that order.
# Pass --primary to target the X11/Wayland primary selection.
#
# tmux can be started outside the graphical session, in which case
# WAYLAND_DISPLAY is unset and wl-copy would fall back to a non-existent
# wayland-0 socket, so the real socket name is discovered here.

primary=''
[ "${1:-}" = "--primary" ] && primary='--primary'

if command -v termux-clipboard-set >/dev/null 2>&1; then
	exec termux-clipboard-set
fi

if command -v wl-copy >/dev/null 2>&1; then
	if [ -z "${WAYLAND_DISPLAY:-}" ] && [ -d "${XDG_RUNTIME_DIR:-}" ]; then
		for sock in "$XDG_RUNTIME_DIR"/wayland-[0-9]*; do
			[ -S "$sock" ] || continue
			WAYLAND_DISPLAY=${sock##*/}
			export WAYLAND_DISPLAY
			break
		done
	fi
	# shellcheck disable=SC2086 # word splitting is intended for the flag
	exec wl-copy $primary
fi

if command -v xclip >/dev/null 2>&1; then
	if [ -n "$primary" ]; then
		exec xclip -selection primary
	fi
	exec xclip -selection clipboard
fi

if command -v pbcopy >/dev/null 2>&1; then
	exec pbcopy
fi

echo "clip-copy: no clipboard tool found" >&2
exit 1
