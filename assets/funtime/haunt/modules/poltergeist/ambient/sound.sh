#!/usr/bin/env bash
if command -v canberra-gtk-play >/dev/null; then
    canberra-gtk-play -i dialog-warning 2>/dev/null
elif command -v paplay >/dev/null && [[ -f /usr/share/sounds/freedesktop/stereo/dialog-warning.oga ]]; then
    paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga 2>/dev/null
elif command -v speaker-test >/dev/null; then
    timeout 1 speaker-test -t sine -f 110 -l 1 >/dev/null 2>&1
fi
exit 0
