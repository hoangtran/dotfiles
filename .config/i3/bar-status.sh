#!/bin/sh
# bar-status.sh - the i3bar status_command (see the bar block in ./config).
# i3status-rs where it's installed (Arch package; built from source on dev-pc), with
# ~/.config/i3status-rust/config.toml plus hosts/<hostname>.toml appended when that file exists
# (TOML [[block]] entries just add up, so a host file adds blocks after the shared ones).
# Plain i3status otherwise.
dir="$HOME/.config/i3status-rust"
if command -v i3status-rs >/dev/null; then
	conf="$dir/config.toml"
	host="$dir/hosts/$(hostname).toml"
	if [ -f "$host" ]; then
		out="${XDG_RUNTIME_DIR:-/tmp}/i3status-rs-$(id -u).toml"
		cat "$conf" "$host" >"$out" && conf="$out"
	fi
	exec i3status-rs "$conf"
fi
exec i3status
