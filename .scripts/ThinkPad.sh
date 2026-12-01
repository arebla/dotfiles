#!/bin/sh

# Find device and its options
#xinput --list
#xinput --list-props <device id>

# =========================================
# Replaced by ~/.scripts/trackpoint/trackpoint-tune
# =========================================

# Touchpad

# touchpad=$(xinput list --name-only | grep -i synaptics | grep -vi trackpoint | head -1)
# xinput --set-prop "$touchpad" "libinput Natural Scrolling Enabled" 1
# xinput --set-prop "$touchpad" "libinput Accel Speed" 0.30
# xinput --set-prop "$touchpad" "libinput Tapping Enabled" 1
#
##xinput --set-prop "SynPS/2 Synaptics TouchPad" "libinput Accel Profile Enabled" 1 0
##xinput --set-prop "SynPS/2 Synaptics Touchpad" "libinput Scrolling Pixel Distance" 15


# Trackpoint (with the RMI4/SMBus patch)

# trackpoint=$(xinput list --name-only | grep -i trackpoint | head -1)
# xinput --set-prop "$trackpoint" "Coordinate Transformation Matrix" 1 0 0 0 1 0 0 0 1
# xinput --set-button-map "$trackpoint" 1 0 3
# xinput --set-prop "$trackpoint" "libinput Accel Profile Enabled" 0 0 1
# xinput --set-prop "$trackpoint" "libinput Accel Custom Motion Step" 0.1
# xinput --set-prop "$trackpoint" "libinput Accel Custom Motion Points" 0.0 0.2107 0.4544 0.7311 1.0408 1.3834 1.759 2.1675 2.609 3.0835 3.591 4.1314 4.7048 5.3112 5.9506 6.6229 7.0644 7.5059 7.9475 8.389 8.8305 9.272 9.7136 10.1551 10.5966 11.0381 11.4797 11.9212 12.3627 12.8042 13.2458 13.6873


# TrackPoint settings (with the PS/2 fallback)

#xinput --set-prop "TPPS/2 Elan TrackPoint" "libinput Accel Speed" 0.95
#xinput --set-prop "TPPS/2 Elan TrackPoint" "libinput Accel Profile Enabled" 0 1
#xinput --set-prop "TPPS/2 Elan TrackPoint" "Coordinate Transformation Matrix" 2. 0 0 0 2. 0 0 0 1.
#
#trackpoint_id=$(xinput | grep -i "Trackpoint" | sed 's/^.*id=\([0-9]*\)[ \t].*$/\1/')
#xinput set-button-map $trackpoint_id 1 0 3
#
#
# TrackPoint alternative: create local-overrides.quirks in /usr/share/libinput or /etc/libinput.
# [Trackpoint P14s]
# MatchUdevType=pointingstick
# AttrTrackpointMultiplier=1.75
#
# Event id on xinput --list-props and check if applied with
# libinput quirks list /dev/input/event12

# Laptop built-in keyboard (Spanish ISO)
laptop_id=$(xinput list | grep "AT Translated Set 2 keyboard" | grep -o "id=[0-9]*" | cut -d= -f2)
#if [ -n "$laptop_id" ]; then
#    setxkbmap -device "$laptop_id" es
#fi

# External 2.4G wireless or wired keyboard (English US)
# Picks the first matching "2.4G Wireless Keyboard" or "AL66" that sends keycodes
external_id=$(xinput list | grep -E "2.4G Wireless Keyboard|AL66" | grep -v "Consumer\|System\|Mouse" | grep -o "id=[0-9]*" | head -1 | cut -d= -f2)
if [ -n "$external_id" ]; then
    setxkbmap -device "$external_id" us
    # Compose key to right alt
    setxkbmap -device "$external_id" -option compose:ralt
    setxkbmap -device "$laptop_id" es
    setxkbmap -device "$laptop_id" -option ""
    export XCOMPOSEFILE="$HOME/.XCompose.external"
else
    export XCOMPOSEFILE="$HOME/.XCompose.laptop"
fi
