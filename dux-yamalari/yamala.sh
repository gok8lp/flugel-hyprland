#!/usr/bin/env bash
# dux-ozel: Dux'un o an çalışan (gömülü) arayüzünü kopyalar, yamalar/ içindeki değişiklikleri uygular
# ve ui/ klasörünü yeni sürüme göre yeniler. Yama uymazsa hiçbir şeyi değiştirmez, bildirim gösterir.
set -euo pipefail

D="$HOME/.local/share/dux-ozel"
SURUM="$(pacman -Q dux-shell 2>/dev/null | awk '{print $2}')"
[ -n "$SURUM" ] || exit 0

# Gömülü arayüz /run/user/<uid>/dms-shell/<hash> altına açılır; en yenisini al
KAYNAK="$(ls -dt /run/user/"$(id -u)"/dms-shell/*/ 2>/dev/null | head -1)"
KAYNAK="${KAYNAK%/}"
if [ -z "$KAYNAK" ] || [ ! -f "$KAYNAK/shell.qml" ]; then
    echo "Gömülü Dux arayüzü bulunamadı" >&2
    exit 1
fi

GECICI="$(mktemp -d "$D/.yeni-XXXXXX")"
trap 'rm -rf -- "${GECICI:?}"' EXIT

cp -a "$KAYNAK" "$GECICI/taban"
cp -a "$KAYNAK" "$GECICI/ui"
chmod -R u+w "$GECICI/taban" "$GECICI/ui"

for y in "$D"/yamalar/*.patch; do
    [ -e "$y" ] || continue
    if ! patch -d "$GECICI/ui" -p1 --forward --batch --silent < "$y"; then
        notify-send -a Dux -u critical "Dux özelleştirmeleri uygulanamadı" \
            "$(basename "$y") yeni Dux sürümüne ($SURUM) uymadı. Orijinal Dux kullanılıyor."
        exit 1
    fi
done

echo "$SURUM" > "$GECICI/ui/.taban-surum"
rm -rf -- "${D:?}/taban.eski" "${D:?}/ui.eski"
[ -d "$D/taban" ] && mv "$D/taban" "$D/taban.eski"
[ -d "$D/ui" ] && mv "$D/ui" "$D/ui.eski"
mv "$GECICI/taban" "$D/taban"
mv "$GECICI/ui" "$D/ui"
rm -rf -- "${D:?}/taban.eski" "${D:?}/ui.eski"
echo "Yamalar Dux $SURUM için uygulandı"
