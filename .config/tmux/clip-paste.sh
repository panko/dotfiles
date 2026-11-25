#!/bin/sh
# Print the system clipboard to stdout.
# Tries Termux -> Wayland -> X11 -> macOS, in that order.
# Same socket discovery as clip-copy.sh.

if command -v termux-clipboard-get >/dev/null 2>&1; then
	exec termux-clipboard-get
fi

if command -v wl-paste >/dev/null 2>&1; then
	if [ -z "${WAYLAND_DISPLAY:-}" ] && [ -d "${XDG_RUNTIME_DIR:-}" ]; then
		for sock in "$XDG_RUNTIME_DIR"/wayland-[0-9]*; do
			[ -S "$sock" ] || continue
			WAYLAND_DISPLAY=${sock##*/}
			export WAYLAND_DISPLAY
			break
		done
	fi
	exec wl-paste --no-newline
fi

if command -v xclip >/dev/null 2>&1; then
	exec xclip -o -selection clipboard
fi

if command -v pbpaste >/dev/null 2>&1; then
	exec pbpaste
fi

echo "clip-paste: no clipboard tool found" >&2
exit 1
