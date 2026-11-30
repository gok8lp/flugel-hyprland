#!/bin/sh
# kullanım: uygula.sh <sink-adı|stereo>
# Efekt seçilince kulaklık (donanım) sesi %100'e çıkar, ses efektin kendi
# kaydırıcısından ayarlanır. Stereoya dönünce kulaklık sesi efektte kalan
# seviyeye iner. Sıra önemli: ses hiçbir an yükselmesin diye kulaklık sesi
# efekte geçerken akışlar taşındıktan SONRA artar, stereoya dönerken
# akışlar taşınmadan ÖNCE iner.
state="${XDG_DATA_HOME:-$HOME/.local/share}/headset-surround/state"
cihaz=$(sed -n 's/^device=//p' "$state" 2>/dev/null)
onceki=$(pactl get-default-sink 2>/dev/null)
hedef="$1"
if [ "$hedef" = stereo ]; then
  hedef="$cihaz"
  [ -n "$hedef" ] || hedef=$(sed -n 's/^previous_default=//p' "$state" 2>/dev/null)
fi
[ -n "$hedef" ] || exit 1

ses_al() { pactl get-sink-volume "$1" 2>/dev/null | grep -oE '[0-9]+%' | head -1; }

akislari_tasi() {
  pactl set-default-sink "$hedef"
  pactl list short sink-inputs 2>/dev/null | cut -f1 | while read -r i; do
    pactl move-sink-input "$i" "$hedef" 2>/dev/null
  done
}

case "$hedef" in
  headset_*)
    # Önceki seviyeyi efekte taşı, akışları geçir, en son kulaklığı aç
    case "$onceki" in
      "$cihaz"|headset_*)
        v=$(ses_al "$onceki"); [ -n "$v" ] && pactl set-sink-volume "$hedef" "$v" ;;
    esac
    akislari_tasi
    [ -n "$cihaz" ] && pactl set-sink-volume "$cihaz" 100%
    ;;
  *)
    # Önce kulaklığı efektin seviyesine indir, sonra akışları geçir
    case "$onceki" in
      headset_*)
        v=$(ses_al "$onceki"); [ -n "$v" ] && pactl set-sink-volume "$hedef" "$v" ;;
    esac
    akislari_tasi
    ;;
esac
