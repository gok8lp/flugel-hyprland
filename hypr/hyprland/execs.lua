local vars = require("variables")
local fn   = require("utils.functions")

hl.on("hyprland.start", function()
    -- 2026-11-29: Claude uygulamasında yazım denetimi Türkçe + İngilizce (uygulama açılmadan önce)
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/yazim-dilleri")
    -- 2026-11-17: KDE Wallet'ı giriş parolasıyla otomatik aç (greetd PAM'deki pam_kwallet5 ile eşleşir)
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    -- 2026-11-17: Mullvad arayüzü pencere açmadan tepside başlasın (VPN'i daemon zaten otomatik bağlıyor)
    hl.exec_cmd("pgrep -x mullvad-gui >/dev/null || mullvad-vpn")
    -- 2026-12-11: Bitwarden açılışta başlasın (Hyprland ~/.config/autostart okumuyor)
    hl.exec_cmd("pgrep -f bitwarden-desktop >/dev/null || bitwarden-desktop")

    -- Keyring (kuruluysa). Polkit: hyprpolkitagent systemd servisiyle başlıyor.
    hl.exec_cmd("command -v gnome-keyring-daemon >/dev/null && gnome-keyring-daemon --start --components=secrets")

    -- Pano geçmişi (cliphist + wl-clipboard kuruluysa)
    hl.exec_cmd("command -v cliphist >/dev/null && wl-paste --type text --watch cliphist store")
    hl.exec_cmd("command -v cliphist >/dev/null && wl-paste --type image --watch cliphist store")

    -- 30 günlük çöpü temizle (trash-cli kuruluysa)
    hl.exec_cmd("command -v trash-empty >/dev/null && trash-empty 30")

    -- İmleç
    hl.exec_cmd("hyprctl setcursor " .. vars.cursorTheme .. " " .. vars.cursorSize)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. vars.cursorTheme)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. vars.cursorSize)

    -- Gece ışığı (gammastep kuruluysa)
    hl.exec_cmd("[ -x /usr/lib/geoclue-2.0/demos/agent ] && /usr/lib/geoclue-2.0/demos/agent")
    hl.exec_cmd("command -v gammastep >/dev/null && sleep 1 && gammastep")

    -- 2026-12-11: mpris-proxy kaldırıldı; DMS "Bluetooth media controls" aynı işi yapıyor (çift oynatıcı oluyordu)
    -- hl.exec_cmd("mpris-proxy")

    -- 2026-11-29: Altı Quickshell paneli (ekran köşeleri, sağ/sol/müzik/kulaklık paneli,
    -- ekran görüntüsü seçici) tek süreçte: ~/.config/quickshell/paneller (önce 6 ayrı qs süreci)
    hl.exec_cmd("qs -c paneller")
    -- 2026-11-29: pildeyken gizli alandaki Spotify/Obsidian dondurulur (~/.local/bin/arka-uyut)
    hl.exec_cmd("systemctl --user restart arka-uyut.service")
end)

-- Resizer listeners
local function apply_resizer_rules(win)
    local match_str = function(pattern, field, exact)
        return function(w)
            return w[field] and string.find(w[field], pattern, 1, exact)
        end
    end
    local match_title = function(pattern, exact) return match_str(pattern, "title", exact) end
    local match_class = function(pattern, exact) return match_str(pattern, "class", exact) end

    local match_tag = function(tag)
        return function(w)
            for _, t in ipairs(w.tags) do
                if t == tag or t == tag .. "*" then
                    return true
                end
            end
            return false
        end
    end

    local float_center = {} -- 2026-11-13: yüzen pencere yok
    local pip_actions = fn.move_actions(win) or {}

    -- Bitwarden
    fn.resizer(win, match_class("Bitwarden", true), 20, 54, float_center)                                                -- Native app
    fn.resizer(win, match_title("^Extension: %(Bitwarden Password Manager%) %- Bitwarden", false), 20, 54, float_center) -- Firefox
    fn.resizer(win, match_class("nngceckbapebfimnlniiiahkandclblb", true), 20, 54, float_center)                         -- Chromium

    -- Picture in picture
    -- 2026-12-11: kapatıldı. Her başlık/sınıf değişiminde PiP'i imlecin olduğu monitörün
    -- sağ altına ilk boyutla taşıyordu. Konum ve boyutu user.lua'daki PiP bloğu yönetiyor.
    -- fn.resizer(win, match_title("^Picture[- ]in[- ][Pp]icture$", false), 0, 0, pip_actions)

    -- Tags, because window rules are unreliable
    fn.resizer(win, match_tag("float_60_70"), 60, 70, float_center)
    fn.resizer(win, match_tag("float_70_80"), 70, 80, float_center)
    fn.resizer(win, match_tag("float_50_60"), 50, 60, float_center)
end

hl.on("window.class", apply_resizer_rules)
hl.on("window.title", apply_resizer_rules)
hl.on("window.open", apply_resizer_rules)

-- Tag shenanigans, there is no way to only detect when a window's tags change
local lastTags = {}

local function tag_key(tags)
    local copy = {}
    for _, tag in ipairs(tags) do
        copy[#copy + 1] = tag:gsub("%*$", "")
    end
    table.sort(copy)
    return table.concat(copy, "\0")
end

hl.on("window.update_rules", function(win)
    local id = win.stable_id
    local key = tag_key(win.tags)
    if lastTags[id] == key then
        return
    end
    lastTags[id] = key
    apply_resizer_rules(win)
end)

hl.on("window.close", function(win)
    lastTags[win.stable_id] = nil
end)
