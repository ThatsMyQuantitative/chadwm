#!/bin/sh

brightnessctl -q set 50% &
xset r rate 200 50 &
setxkbmap -option ctrl:nocaps &
picom &

dash ~/.config/chadwm/scripts/bar.sh &
while type chadwm >/dev/null; do chadwm && continue || break; done
