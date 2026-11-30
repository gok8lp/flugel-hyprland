#!/usr/bin/env bash
# dux-ozel: dms.service bu betikle başlar.
# Özelleştirilmiş arayüz kurulu Dux sürümüne uyuyorsa onu, uymuyorsa orijinal Dux'u çalıştırır.
# Orijinal Dux çalıştığında, gömülü arayüz açıldıktan sonra yamalar yeni sürüme yeniden uygulanır.
D="$HOME/.local/share/dux-ozel"
SURUM="$(pacman -Q dux-shell 2>/dev/null | awk '{print $2}')"

if [ -n "$SURUM" ] && [ -f "$D/ui/.taban-surum" ] && [ "$(cat "$D/ui/.taban-surum")" = "$SURUM" ]; then
    exec /usr/bin/dms run --session -c "$D/ui"
fi

(
    sleep 20
    if "$D/yamala.sh"; then
        notify-send -a Dux "Dux özelleştirmeleri hazır" \
            "Yeni Dux sürümüne ($SURUM) uygulandı. Etkinleşmesi için oturumu yeniden açın veya Ctrl+Super+Alt+R'ye basın."
    fi
) &
exec /usr/bin/dms run --session
