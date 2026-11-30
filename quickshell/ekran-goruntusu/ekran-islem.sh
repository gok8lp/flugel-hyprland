#!/usr/bin/env bash
set -euo pipefail

EYLEM="${1:-}"
KAYIT_DIZIN="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$KAYIT_DIZIN"

case "$EYLEM" in
  tam)
    DOSYA="$KAYIT_DIZIN/screenshot-$(date '+%Y-%m-%d_%H.%M.%S').png"
    grim "$DOSYA"
    wl-copy < "$DOSYA"
    notify-send -a "Ekran Görüntüsü" -i "image-x-generic" "Ekran görüntüsü alındı" "Panoya kopyalandı ve kaydedildi: $DOSYA"
    ;;
  kirp)
    X="$2"; Y="$3"; W="$4"; H="$5"; TMP="$6"; MOD="${7:-copy}"
    [ "$W" -le 0 ] || [ "$H" -le 0 ] && { rm -f "$TMP"; exit 0; }
    KIRPILMIS="${TMP%.png}-kirp.png"
    ffmpeg -y -loglevel error -i "$TMP" -vf "crop=${W}:${H}:${X}:${Y}" -frames:v 1 "$KIRPILMIS"
    case "$MOD" in
      copy)
        DOSYA="$KAYIT_DIZIN/screenshot-$(date '+%Y-%m-%d_%H.%M.%S').png"
        cp "$KIRPILMIS" "$DOSYA"
        wl-copy < "$DOSYA"
        notify-send -a "Ekran Görüntüsü" -i "image-x-generic" "Ekran görüntüsü alındı" "Panoya kopyalandı ve kaydedildi: $DOSYA"
        ;;
      edit)
        if command -v satty >/dev/null 2>&1; then
          satty -f "$KIRPILMIS"
        elif command -v swappy >/dev/null 2>&1; then
          swappy -f "$KIRPILMIS"
        else
          DOSYA="$KAYIT_DIZIN/screenshot-$(date '+%Y-%m-%d_%H.%M.%S').png"
          cp "$KIRPILMIS" "$DOSYA"
          wl-copy < "$DOSYA"
          notify-send -a "Ekran Görüntüsü" "Düzenleyici kurulu değil" "satty veya swappy bulunamadı; görüntü panoya kopyalandı."
        fi
        ;;
      search)
        URL=$(curl -sF "files[]=@${KIRPILMIS}" "https://uguu.se/upload" | python3 -c "import sys,json; print(json.load(sys.stdin)['files'][0]['url'])" 2>/dev/null || true)
        if [ -n "$URL" ]; then
          xdg-open "https://lens.google.com/uploadbyurl?url=${URL}" >/dev/null 2>&1 &
        else
          notify-send -a "Ekran Görüntüsü" "Görsel arama başarısız" "Görsel yüklenemedi."
        fi
        ;;
      ocr)
        if command -v tesseract >/dev/null 2>&1; then
          LANGS=$(tesseract --list-langs 2>/dev/null | awk 'NR>1{print $1}' | tr '\n' '+' | sed 's/+$//')
          METIN=$(tesseract "$KIRPILMIS" stdout -l "${LANGS:-eng}" 2>/dev/null || true)
          if [ -n "$METIN" ]; then
            printf '%s' "$METIN" | wl-copy
            notify-send -a "Ekran Görüntüsü" "Metin kopyalandı" "Seçili alandaki metin panoya alındı."
          else
            notify-send -a "Ekran Görüntüsü" "Metin bulunamadı" "Seçili alanda tanınabilir metin yok."
          fi
        else
          notify-send -a "Ekran Görüntüsü" "OCR kurulu değil" "Metin tanıma için tesseract paketi gerekir."
        fi
        ;;
      qr)
        if command -v ZXingReader >/dev/null 2>&1; then
          QR=$(ZXingReader -single -bytes "$KIRPILMIS" 2>/dev/null || true)
        elif command -v zbarimg >/dev/null 2>&1; then
          QR=$(zbarimg -q --raw "$KIRPILMIS" 2>/dev/null || true)
        else
          notify-send -a "Ekran Görüntüsü" "QR tarayıcı kurulu değil" "QR okuma için zxing-cpp veya zbar paketi gerekir."
          QR=""
        fi
        if [ -n "${QR:-}" ]; then
          printf '%s' "$QR" | wl-copy
          notify-send -a "Ekran Görüntüsü" "QR kodu kopyalandı" "$QR"
        fi
        ;;
      record|record_sound)
        if pgrep -x wf-recorder >/dev/null 2>&1; then
          pkill -INT -x wf-recorder
          notify-send -a "Ekran Kaydı" "Kayıt durduruldu" "Video kaydedildi."
        else
          KAYIT_VIDEO="$KAYIT_DIZIN/kayit-$(date '+%Y-%m-%d_%H.%M.%S').mp4"
          SES_ARG=""
          [ "$MOD" = "record_sound" ] && SES_ARG="-a"
          setsid wf-recorder -g "${X},${Y} ${W}x${H}" $SES_ARG -f "$KAYIT_VIDEO" >/dev/null 2>&1 &
          notify-send -a "Ekran Kaydı" "Kayıt başladı" "Durdurmak için yeniden seçim açıp kayda basın."
        fi
        ;;
    esac
    rm -f "$TMP" "$KIRPILMIS"
    ;;
esac
