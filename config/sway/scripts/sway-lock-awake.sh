#!/bin/bash

set -eu

# Hold the inhibitor until this script exits after unlocking.
if [ "${1:-}" != --inhibited ]; then
  # Keep idle timers active so the display-only swayidle can blank screens.
  exec systemd-inhibit \
    --what=sleep:handle-lid-switch \
    --mode=block \
    --who="Sway keep-awake lock" \
    --why="Keep the GSM modem and background processes running while locked" \
    "$0" --inhibited
fi

# Ignore repeated launches while this mode is already active.
exec 9>"${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}/sway-lock-awake.lock"
flock -n 9 || exit 0

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
# A blue background distinguishes keep-awake mode from the normal black lock.
bash "$config_dir/sway/scripts/sway-lock.sh" --color 2d4f67

display_idle_pid=
cleanup() {
  if [ -n "$display_idle_pid" ]; then
    kill "$display_idle_pid" 2>/dev/null || true
    wait "$display_idle_pid" 2>/dev/null || true
  fi
  swaymsg 'output * power on' >/dev/null || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Only start blanking once sway-lock.sh has successfully locked the session.
# Input wakes the lock screen; fifteen seconds of inactivity powers it off again.
swayidle -w \
  timeout 15 'swaymsg "output * power off"' \
    resume 'swaymsg "output * power on"' &
display_idle_pid="$!"

# sway-lock.sh daemonizes swaylock, so keep the inhibitor alive until it exits.
while pgrep -u "$UID" -x swaylock >/dev/null; do
  sleep 1
done
