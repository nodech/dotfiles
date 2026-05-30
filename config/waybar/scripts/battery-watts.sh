#!/usr/bin/env bash
set -euo pipefail

battery="${BATTERY_DEVICE:-$(upower -e | grep -m1 'battery_')}"
info="$(upower -i "$battery")"

state="$(awk -F: '/state:/ {gsub(/^[ \t]+/, "", $2); print $2; exit}' <<< "$info")"
percent="$(awk '/percentage:/ {gsub("%", "", $2); print $2; exit}' <<< "$info")"
rate="$(awk '/energy-rate:/ {print $2; exit}' <<< "$info")"

if [[ "$state" != "discharging" ]]; then
  printf '{"text":"","tooltip":"Battery %s%%, state: %s","class":"hidden"}\n' "$percent" "$state"
  exit 0
fi

if [[ -z "${rate:-}" ]]; then
  rate="0"
fi

if awk -v r="$rate" 'BEGIN { exit !(r < 8) }'; then
  class="good"
elif awk -v r="$rate" 'BEGIN { exit !(r < 12) }'; then
  class="normal"
elif awk -v r="$rate" 'BEGIN { exit !(r < 18) }'; then
  class="warning"
else
  class="critical"
fi

runtime="$(awk -v p="$percent" -v r="$rate" -v full="$(awk '/energy-full:/ {print $2; exit}' <<< "$info")" '
  BEGIN {
    if (r <= 0 || full <= 0) {
      print "unknown"
      exit
    }

    hours = (full * p / 100) / r
    h = int(hours)
    m = int((hours - h) * 60)

    printf "%dh%02dm", h, m
  }
')"

rate_whole="${rate%%.*}"
text="${rate_whole}W"

tooltip="Battery drain: ${rate_whole}W\nCharge: ${percent}%\nEstimated runtime: ${runtime}"

printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' "$text" "$tooltip" "$class"
