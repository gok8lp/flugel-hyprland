#!/usr/bin/env bash
# flugel-hyprland kurulumu.
#   ./kur.sh           kullanıcı dosyaları (~/.config, ~/.local)
#   ./kur.sh --sistem  ayrıca /etc ve /usr/local/bin parçaları (sudo ister)
# Üzerine yazılacak her şey önce ~/yedekler/flugel-hyprland-<tarih>/ altına yedeklenir.
set -euo pipefail

KOK="$(cd "$(dirname "$0")" && pwd)"
YEDEK="$HOME/yedekler/flugel-hyprland-$(date +%Y%m%d-%H%M%S)"
PANELLER=(ekran-goruntusu ekran-koseleri kulaklik-panel muzik-panel paneller sag-panel sol-panel)
FONT_URL='https://github.com/google/material-design-icons/raw/master/variablefont/MaterialSymbolsRounded%5BFILL,GRAD,opsz,wght%5D.ttf'
FONT="$HOME/.local/share/fonts/MaterialSymbolsRounded.ttf"

yedekle() {
    local hedef="$1"
    [ -e "$hedef" ] || return 0
    mkdir -p "$YEDEK$(dirname "$hedef")"
    cp -a "$hedef" "$YEDEK$hedef"
}

kopyala() {  # kopyala <kaynak> <hedef>
    yedekle "$2"
    mkdir -p "$(dirname "$2")"
    cp -a "$1" "$2"
}

echo "Yedek klasörü: $YEDEK"

# Hyprland (Lua)
for f in "$KOK"/hypr/*.lua "$KOK"/hypr/toggles.json; do
    [ "$(basename "$f")" = dms-binds-user.lua ] && continue
    kopyala "$f" "$HOME/.config/hypr/$(basename "$f")"
done
for d in hyprland utils scheme; do
    yedekle "$HOME/.config/hypr/$d"
    mkdir -p "$HOME/.config/hypr/$d"
    cp -a "$KOK/hypr/$d/." "$HOME/.config/hypr/$d/"
done
kopyala "$KOK/hypr/dms-binds-user.lua" "$HOME/.config/hypr/dms/binds-user.lua"

# Quickshell panelleri
for p in "${PANELLER[@]}"; do
    yedekle "$HOME/.config/quickshell/$p"
    rm -rf "$HOME/.config/quickshell/$p"
    mkdir -p "$HOME/.config/quickshell"
    cp -a "$KOK/quickshell/$p" "$HOME/.config/quickshell/$p"
done

# Simge fontu: bir kez indir, panellere bağla
if [ ! -s "$FONT" ]; then
    mkdir -p "$(dirname "$FONT")"
    echo "Material Symbols Rounded indiriliyor..."
    curl -fL --retry 3 -o "$FONT" "$FONT_URL"
    fc-cache -f >/dev/null 2>&1 || true
fi
for p in kulaklik-panel muzik-panel sag-panel sol-panel ekran-goruntusu; do
    ln -sf "$FONT" "$HOME/.config/quickshell/$p/MaterialSymbolsRounded.ttf"
done

# Dux ayarları ve yamaları
kopyala "$KOK/dms/settings.json" "$HOME/.config/dms/settings.json"
if [ ! -f /etc/pam.d/dankshell-yuz ] && [ "${1:-}" != "--sistem" ]; then
    # Yüz tanımalı PAM dosyası yoksa Dux kendi varsayılan kilit doğrulamasını kullansın
    python3 - "$HOME/.config/dms/settings.json" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p)); d["lockPamPath"] = ""; json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
PY
fi
mkdir -p "$HOME/.local/share/dux-ozel"
cp -a "$KOK/dux-yamalari/yamalar" "$KOK/dux-yamalari/yamala.sh" "$KOK/dux-yamalari/baslat.sh" "$HOME/.local/share/dux-ozel/"
chmod +x "$HOME/.local/share/dux-ozel/"*.sh
kopyala "$KOK/dux-yamalari/systemd/ozel.conf" "$HOME/.config/systemd/user/dms.service.d/ozel.conf"

# Tema ve uygulama ayarları (__HOME__ yer tutucusu gerçek ev klasörüyle değişir)
kopyala "$KOK/config/qt6ct/qt6ct.conf" "$HOME/.config/qt6ct/qt6ct.conf"
mkdir -p "$HOME/.config/qt6ct"
cp -a "$KOK/config/qt6ct/colors" "$KOK/config/qt6ct/qss" "$HOME/.config/qt6ct/"
kopyala "$KOK/config/ghostty/config.ghostty" "$HOME/.config/ghostty/config.ghostty"
for d in shaders themes; do
    [ -d "$KOK/config/ghostty/$d" ] && mkdir -p "$HOME/.config/ghostty/$d" && cp -a "$KOK/config/ghostty/$d/." "$HOME/.config/ghostty/$d/"
done
sed -i "s#__HOME__#$HOME#g" "$HOME/.config/qt6ct/qt6ct.conf" "$HOME/.config/ghostty/config.ghostty"
for f in "$KOK"/config/environment.d/*.conf; do kopyala "$f" "$HOME/.config/environment.d/$(basename "$f")"; done
kopyala "$KOK/config/gtk-3.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"
kopyala "$KOK/config/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
if [ -f "$HOME/.config/kdeglobals" ] && ! grep -q '^TerminalApplication=' "$HOME/.config/kdeglobals"; then
    yedekle "$HOME/.config/kdeglobals"
    printf '\n[General]\n%s\n' "$(cat "$KOK/config/kdeglobals.parca")" >> "$HOME/.config/kdeglobals"
fi

# Betikler ve kullanıcı servisleri
mkdir -p "$HOME/.local/bin"
for f in "$KOK"/bin/*; do kopyala "$f" "$HOME/.local/bin/$(basename "$f")"; chmod +x "$HOME/.local/bin/$(basename "$f")"; done
for f in "$KOK"/systemd/*.service; do kopyala "$f" "$HOME/.config/systemd/user/$(basename "$f")"; done
systemctl --user daemon-reload
systemctl --user enable --now tema-oto.service arka-uyut.service 2>/dev/null || echo "Uyarı: kullanıcı servisleri etkinleştirilemedi (Hyprland oturumunda tekrar deneyin)."

# Sistem parçaları (isteğe bağlı)
if [ "${1:-}" = "--sistem" ]; then
    echo "Sistem parçaları kuruluyor (sudo)..."
    for f in "$KOK"/sistem/usr-local-bin/*; do sudo install -Dm755 "$f" "/usr/local/bin/$(basename "$f")"; done
    for f in "$KOK"/sistem/udev/*.rules; do sudo install -Dm644 "$f" "/etc/udev/rules.d/$(basename "$f")"; done
    sudo install -Dm644 "$KOK/sistem/systemd/guc-profili.service" /etc/systemd/system/guc-profili.service
    for f in "$KOK"/sistem/greetd/*; do
        [ -e "/etc/greetd/$(basename "$f")" ] && sudo cp -a "/etc/greetd/$(basename "$f")" "/etc/greetd/$(basename "$f").flugel-yedek"
        sudo install -Dm644 "$f" "/etc/greetd/$(basename "$f")"
    done
    if command -v howdy >/dev/null 2>&1; then
        sudo install -Dm644 "$KOK/sistem/pam.d/dankshell-yuz" /etc/pam.d/dankshell-yuz
    else
        echo "Howdy kurulu değil: yüz tanımalı kilit atlandı. Dux ayarlarında lockPamPath'i boşaltın."
    fi
    sudo udevadm control --reload
    sudo systemctl daemon-reload
    sudo systemctl enable guc-profili.service
fi

echo
echo "Kurulum tamam. Yedek: $YEDEK"
echo "Hyprland'den çıkıp yeniden girin. Dux yamaları ilk açılıştan yaklaşık 20 sn sonra uygulanır."
