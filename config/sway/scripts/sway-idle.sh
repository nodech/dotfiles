#!/bin/bash

set -eu

pidfile="${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}/swayidle.pid"

if [ -r "$pidfile" ]; then
  oldpid="$(cat "$pidfile")"
  if [ -n "$oldpid" ] && kill -0 "$oldpid" 2>/dev/null; then
    kill "$oldpid"
  fi
fi

swayidle -w \
  timeout 240 "$XDG_CONFIG_HOME/sway/scripts/sway-lock.sh" \
  timeout 300 "systemctl suspend" \
  before-sleep "$XDG_CONFIG_HOME/sway/scripts/sway-lock.sh" &

  # timeout 100 'swaymsg "output * power off"' \
  #   resume 'swaymsg "output * power on"' \

pid="$!"
printf '%s\n' "$pid" > "$pidfile"

wait "$pid" || status="$?"

if [ "$(cat "$pidfile" 2>/dev/null || true)" = "$pid" ]; then
  rm -f "$pidfile"
fi

exit "${status:-0}"
