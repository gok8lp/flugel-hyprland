#!/bin/sh
# Çıktı: default=<sink>, dev=<sabitlenmiş cihaz>, desc=<cihaz adı>, var=<profil sink'i> satırları
state="${XDG_DATA_HOME:-$HOME/.local/share}/headset-surround/state"
echo "default=$(pactl get-default-sink 2>/dev/null)"
dev=$(sed -n 's/^device=//p' "$state" 2>/dev/null)
echo "dev=$dev"
pactl list sinks 2>/dev/null | awk -v n="$dev" '
  /^[ \t]*Name:/ { nm=$2 }
  /^[ \t]*Description:/ { sub(/^[ \t]*Description: /,""); if (nm==n) print "desc=" $0 }'
pactl list short sinks 2>/dev/null | awk '$2 ~ /^headset_(surround|cinema|bass)$/ { print "var=" $2 }'
