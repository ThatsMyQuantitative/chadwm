#!/bin/dash

# ^c$var^ = fg color
# ^b$var^ = bg color

interval=0

# load colors
. ~/.config/chadwm/scripts/bar_themes/tundra

# CPU utilisation % from /proc/stat deltas between loop iterations
read_cpu() {
  read -r _ u n s i w q sq st _ < /proc/stat
  cpu_idle=$((i + w))
  cpu_total=$((u + n + s + i + w + q + sq + st))
}

cpu() {
  printf "^c$black^ ^b$green^ CPU"
  printf "^c$white^ ^b$grey^ %s%% ^b$black^" "$cpu_pct"
}

cpu_temp() {
  t=""
  for h in /sys/class/hwmon/hwmon*; do
    [ "$(cat "$h/name" 2>/dev/null)" = coretemp ] && t=$(cat "$h/temp1_input" 2>/dev/null) && break
  done
  [ -z "$t" ] && t=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | tail -1)
  printf "^d^^c$orange^ ^c$white^%s°C" "$((t / 1000))"
}

ram() {
  ram_pct=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t + 0.5}' /proc/meminfo)
  printf "^d^^c$darkblue^󰘚 ^c$white^%s%%" "$ram_pct"
}

battery() {
  val="$(cat /sys/class/power_supply/BAT0/capacity)"
  printf "^c$black^ ^b$red^ BAT"
  printf "^c$white^ ^b$grey^ $val ^b$black^"
}

wlan() {
	case "$(cat /sys/class/net/wl*/operstate 2>/dev/null)" in
	up) printf "^c$black^ ^b$blue^ 󰤨 ^d^%s" " ^c$blue^Connected" ;;
	down) printf "^c$black^ ^b$blue^ 󰤭 ^d^%s" " ^c$blue^Disconnected" ;;
	esac
}

day_date() {
  printf "^c$blue^󰃭 ^c$white^%s" "$(date '+%a %d %b')"
}

clock() {
	printf "^c$black^ ^b$darkblue^ 󱑆 "
	printf "^c#ffffff^^b$blue^ $(date '+%H:%M')  "
}

read_cpu
prev_idle=$cpu_idle prev_total=$cpu_total
cpu_pct=0
sleep 0.5  # short initial sample so the first CPU reading is meaningful

while true; do
  read_cpu
  d_total=$((cpu_total - prev_total))
  d_idle=$((cpu_idle - prev_idle))
  [ "$d_total" -gt 0 ] && cpu_pct=$(( (100 * (d_total - d_idle) + d_total / 2) / d_total ))
  prev_idle=$cpu_idle prev_total=$cpu_total

  xsetroot -name "$(cpu)  $(cpu_temp)   $(ram)  $(battery) $(wlan)  $(day_date)  $(clock)"
  sleep 5
done
