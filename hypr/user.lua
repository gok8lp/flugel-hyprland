-- Kişisel ayarlar (eski ~/.config/caelestia/hypr-user.lua'dan; arayüze bağlı kısımlar çıkarıldı)

-- 2026-11-12: NVIDIA ortam değişkenleri (LIBVA_DRIVER_NAME=nvidia, __GLX_VENDOR_LIBRARY_NAME=nvidia,
-- NVD_BACKEND=direct) kaldırıldı. Ekran Intel'e bağlı; bu değişkenler tüm uygulamaları (Chrome,
-- Electron: Claude, Obsidian) NVIDIA'da video çözmeye zorluyor, Intel kareleri alamadığı için siyah
-- video çıkıyor ve NVIDIA kartı boşuna uyanık kalıyordu. Artık her şey varsayılan olarak Intel'de.
-- Bir uygulamayı NVIDIA'da çalıştırmak için:
--   __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia __VK_LAYER_NV_optimus=NVIDIA_only <uygulama>
--
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Eski ayarlar penceresinden kaydedilmiş Hyprland tercihleri
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/hyprland/shellOverrides/main.lua")

hl.config({input = {kb_layout = "tr", kb_options = "",
    touchpad = {tap_to_click = true, natural_scroll = true, disable_while_typing = true}}})
hl.config({general = {resize_on_border = true, extend_border_grab_area = 15}})

-- Fareyle taşı/boyutlandır (Super'e ek olarak Alt ile de)
hl.bind("ALT + mouse:272", hl.dsp.window.drag(), {mouse = true})
hl.bind("ALT + mouse:273", hl.dsp.window.resize(), {mouse = true})

-- Hyprland eklentileri (hyprpm): açılışta etkin olanları yükle
hl.on("hyprland.start", function()
    hl.exec_cmd("command -v hyprpm >/dev/null && hyprpm reload -n")
end)

-- 2026-12-10: Super + O genel görünüm. Hyprspace eklentisi kurulu değildi;
-- DMS'in kendi görünümü kullanılıyor (eklenti derlemesi gerekmez, güncellemede bozulmaz).
hl.bind("SUPER + O", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"), { description = "Genel görünüm (tüm çalışma alanları)" })

-- Dil: İngilizce arayüz (klavye Türkçe kalır)
hl.env("LANG", "en_US.UTF-8")
hl.env("LC_MESSAGES", "en_US.UTF-8")
hl.env("LC_TIME", "en_US.UTF-8")
hl.env("LC_NUMERIC", "en_US.UTF-8")

-- Türkçe klavyede "=" Shift+0 olduğu için: 0'ın sağındaki "*" tuşu genişletir, Shift ile yükseklik
local fn_ = require("utils.functions")
hl.bind("SUPER + asterisk", fn_.resize_active_window(10, 0), { repeating = true })
hl.bind("SUPER + SHIFT + asterisk", fn_.resize_active_window(0, 10), { repeating = true })
hl.bind("SUPER + SHIFT + question", fn_.resize_active_window(0, 10), { repeating = true })

-- Kate: Super + Alt + C
hl.bind("SUPER + ALT + C", hl.dsp.exec_cmd("kate"), { description = "Kate" })

-- Resim içinde resim (PiP), gnome-pip-konum'un Hyprland karşılığı:
--  * ilk açılışta bulunduğu monitörün sağ altında (bar/çerçeve payı düşülerek) açılır
--  * konum ve boyut monitör başına kaydedilir; sonraki açılışta son kullanılan monitörde aynı yerde açılır
--  * monitör çözünürlüğü/ölçeği değiştiyse konum yeni boyuta ölçeklenir; o monitör takılı değilse etkin monitörün sağ altına düşer
--  * yüzen + sabitli (tüm sanal masaüstlerinde, en üstte): Caelestia'nın PiP kuralı (rules.lua) sağlar; bu blok ondan sonra çalışır
-- Kayıt: ~/.local/state/pip-konum-monitor  (satır başına: "son <monitör>" ya da "<monitör> rx ry w h mantıksal_g mantıksal_y")
do
    local pip_dosya = os.getenv("HOME") .. "/.local/state/pip-konum-monitor"
    local function pip_mi(w)
        if not (w and w.title) then return false end
        return string.find(w.title, "^Picture[- ]in[- ][Pp]icture$") ~= nil
            or string.find(w.title, "^Pencere içinde pencere$") ~= nil
    end
    local function mantiksal(m)
        return m.width / m.scale, m.height / m.scale
    end
    local function monitor_bul(ad) -- çıkarılmış monitör adında hata vermesin
        if not ad then return nil end
        local ok, m = pcall(hl.get_monitor, ad)
        if ok then return m end
    end
    local function oku()
        local kayit, son = {}, nil
        local f = io.open(pip_dosya, "r")
        if not f then return kayit, nil end
        for satir in f:lines() do
            local s = satir:match("^son (%S+)$")
            if s then
                son = s
            else
                local ad, rx, ry, w, h, lw, lh = satir:match("^(%S+) (%-?[%d.]+) (%-?[%d.]+) ([%d.]+) ([%d.]+) ([%d.]+) ([%d.]+)$")
                if ad then
                    kayit[ad] = { rx = tonumber(rx), ry = tonumber(ry), w = tonumber(w), h = tonumber(h),
                                  lw = tonumber(lw), lh = tonumber(lh) }
                end
            end
        end
        f:close()
        return kayit, son
    end
    local function yaz(kayit, son)
        local f = io.open(pip_dosya, "w")
        if not f then return end
        if son then f:write("son " .. son .. "\n") end
        for ad, k in pairs(kayit) do
            local fl = math.floor -- kesirli ölçekte (ör. 1.333) %d tam sayı ister
            f:write(string.format("%s %d %d %d %d %d %d\n", ad, fl(k.rx), fl(k.ry), fl(k.w), fl(k.h), fl(k.lw), fl(k.lh)))
        end
        f:close()
    end
    local function sag_alt(m, w, h)
        local lw, lh = mantiksal(m)
        local r = m.reserved or {}
        local pay = math.floor(math.min(lw, lh) * 0.02)
        return math.floor(m.x + lw - w - (r.right or 0) - pay), math.floor(m.y + lh - h - (r.bottom or 0) - pay)
    end
    -- 2026-12-11: her PiP penceresi yalnız bir kez yerleştirilir. Önce başlık değişince
    -- (YouTube'da sonraki videoya geçiş) yeniden yerleştiriliyor, konum kayboluyordu.
    local yerlesti = {}
    local function yerlestir(win)
        if not pip_mi(win) or not win.size then return end
        local id = win.stable_id or win.address
        if id then
            if yerlesti[id] then return end
            yerlesti[id] = true
        end
        local kayit, son = oku()
        local m = monitor_bul(son)
        local k = m and kayit[m.name] or nil
        if not m then m = hl.get_active_monitor() end -- kayıtlı monitör çıkarılmış ya da hiç kayıt yok
        if not m then return end
        local lw, lh = mantiksal(m)
        local w, h, x, y
        if k then
            local ox, oy = lw / k.lw, lh / k.lh -- düzen değiştiyse oranla
            w, h = math.floor(k.w * ox), math.floor(k.h * oy)
            x, y = math.floor(m.x + k.rx * ox), math.floor(m.y + k.ry * oy)
        else
            w, h = win.size.x, win.size.y
            if son and kayit[son] then w, h = kayit[son].w, kayit[son].h end -- boyut eski monitörden taşınır
            x, y = sag_alt(m, w, h)
        end
        -- monitör dışına taşmasın
        x = math.max(m.x, math.min(x, math.floor(m.x + lw - w)))
        y = math.max(m.y, math.min(y, math.floor(m.y + lh - h)))
        hl.dispatch(hl.dsp.window.resize({ x = w, y = h, window = win }))
        hl.dispatch(hl.dsp.window.move({ x = x, y = y, relative = false, window = win }))
    end
    hl.on("window.open", yerlestir)
    hl.on("window.title", yerlestir)
    hl.on("window.close", function(win)
        local id = win and (win.stable_id or win.address)
        if id then yerlesti[id] = nil end
        if not (pip_mi(win) and win.at and win.size) then return end
        -- monitör pencerenin merkezinden: taşınan yüzen pencerede win.monitor eski monitörde kalabiliyor
        local ok, m = pcall(hl.get_monitor_at, { x = win.at.x + win.size.x / 2, y = win.at.y + win.size.y / 2 })
        if not ok or not m then m = win.monitor and monitor_bul(win.monitor.name) end
        if not m then return end
        local lw, lh = mantiksal(m)
        local kayit = oku()
        kayit[m.name] = { rx = win.at.x - m.x, ry = win.at.y - m.y, w = win.size.x, h = win.size.y, lw = lw, lh = lh }
        yaz(kayit, m.name)
    end)
end

-- İletişim alanına (Super+D): Telegram, WhatsApp (ZapZap)
hl.window_rule({ match = { class = "org.telegram.desktop" }, tag = "+communication_app" })
hl.window_rule({ match = { class = "com.rtosta.zapzap" }, tag = "+communication_app" })

-- Monitörler (~/.config/hypr/monitors.lua)
local monitors_file = os.getenv("HOME") .. "/.config/hypr/monitors.lua"
local ok = pcall(dofile, monitors_file)
if not ok then
    hl.monitor({ output = "eDP-1", mode = "2560x1600@60", position = "0x0", scale = 1.25 })
    hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "-1920x0", scale = 1 })
end

-- Alt+Tab: son kullanılan pencereye geç
hl.bind("ALT + TAB", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/pencere-gec"), { description = "Son kullanılan pencereye geç" })
-- Ses çıkışını sırayla değiştir: G633 → Galaxy Buds → laptop hoparlörü
hl.bind("SUPER + ALT + K", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/kulaklik-degistir"), { description = "Kulaklık / ses çıkışı değiştir" })

-- 5 parmakla kaydırma: ilk boş çalışma alanına geç
hl.gesture({ fingers = 5, direction = "swipe", action = function()
    hl.exec_cmd([[hyprctl dispatch 'hl.dsp.focus({ workspace = "empty" })']])
end })

-- X11 uygulamalarını monitör ölçeğiyle eşleştir
hl.config({ xwayland = { force_zero_scaling = false, use_nearest_neighbor = false } })

-- G633 Studio yüzen ve opak
hl.window_rule({ match = { class = "g633-ses" }, opaque = true })

-- Laptop kapağı kapanınca ekranı kilitle
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("dms ipc call lock lock"), { locked = true, description = "Kapak kapanınca kilitle" })

-- 2026-11-12: Caelestia görünümü — pencere kenarlığı yok, çerçeveden biraz boşluk.
-- Böylece alttan çıkan dock ve paneller siyah çerçevenin içinden çıkıyormuş gibi görünür.
-- 2026-11-13: pencereler çerçeveye biraz daha yakın (gaps_out 10 -> 6, gaps_in 2 -> 1)
hl.config({general = {border_size = 0, gaps_out = 6, gaps_in = 1}})

-- 2026-11-13: odaktaki pencere opak, diğerleri hafif saydam (shellOverrides/main.lua'yı ezer)
hl.config({decoration = {active_opacity = 0.96, inactive_opacity = 0.93, fullscreen_opacity = 1.0}})
hl.config({input = {follow_mouse = 1}})
hl.window_rule({ match = { class = "^(mpv)$" }, opaque = true })
-- 2026-12-10: video izlerken saydamlık yok. Tarayıcıda sekme başlığından tanınır
-- (YouTube'da yalnız video sayfası: "Başlık - YouTube"), yerel oynatıcılar sınıftan.
hl.window_rule({ match = { title = ".*( - YouTube|Netflix|Prime Video|Disney\\+|Twitch|Vimeo|Dailymotion|Crunchyroll|BluTV|HBO Max|Exxen|puhutv|tabii|Gain|TOD).*" }, opaque = true })
hl.window_rule({ match = { class = "^(vlc|org\\.gnome\\.Celluloid|org\\.kde\\.haruna|io\\.github\\.celluloid_player\\.Celluloid)$" }, opaque = true })

-- Özel uygulama alanları, yerleşimler ve kısayollar
require("hyprland.ozel-alanlar")

-- 2026-11-13: HİÇBİR pencere yüzmesin (xwayland açılır menüleri hariç); yüzen olan hemen döşemeye alınır
local function yuzmeyi_kapat(win)
    -- tek istisna: Chrome resim içinde resim (video) penceresi yüzen kalır
    local t = win.title or ""
    if t:find("^Picture[- ]in[- ][Pp]icture$") or t:find("^Pencere içinde pencere$") then return end
    local ok, yuzen = pcall(function() return win.floating end)
    if not (ok and yuzen) then return end
    local okx, xw = pcall(function() return win.xwayland end)
    if okx and xw and ((win.class or "") == "" or (win.title or "") == "") then return end
    hl.dispatch(hl.dsp.window.float({ action = "disable", window = win }))
end
hl.on("window.open", yuzmeyi_kapat)
-- 2026-11-13: update_rules kancası KALDIRILDI — Win+sürükle sırasında Hyprland pencereyi geçici
-- yüzen yapıyor, bu kanca anında geri alıp pencereyi küçültüyor/havada bırakıyordu. Yalnız açılışta döşenir.

-- Super + Sol Tık ile pencere yerlerini değiştirme (küçültme/yüzme olmadan doğrudan takas)
hl.unbind("SUPER + mouse:272")
hl.unbind("SUPER + mouse:273")

local suruklenen_pencere = nil

local function imlec_altindaki_pencere()
    local pos = hl.get_cursor_pos()
    local ws = hl.get_active_workspace()
    if not pos or not ws then return nil end
    local wins = hl.get_windows({ mapped = true, workspace = ws })
    for _, w in ipairs(wins) do
        if w.at and w.size then
            local x1, y1 = w.at.x, w.at.y
            local x2, y2 = x1 + w.size.x, y1 + w.size.y
            if pos.x >= x1 and pos.x <= x2 and pos.y >= y1 and pos.y <= y2 then
                return w
            end
        end
    end
    return nil
end

-- 2026-11-13: Hyprland'in kendi sürüklemesi geri geldi (canlı hareket). Döşeli pencere bırakıldığı
-- yerdeki pencerenin yerine yerleşir. Touchpad: Win basılıyken tıkla-basılı tut-sürükle.
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Pencereyi sürükleyerek taşı" })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Pencereyi sürükleyerek boyutlandır" })
hl.bind("SUPER + SHIFT + mouse:272", hl.dsp.window.resize(), { mouse = true, description = "Pencereyi sürükleyerek boyutlandır (touchpad)" })

-- Özel alan (Super+D/T/M/R...) açıkken numaralı/normal çalışma alanına geçilirse özel alan kapansın
hl.on("workspace.active", function(ws)
    local sp = hl.get_active_special_workspace()
    if not sp then return end
    local ad = ws and ws.name or ""
    if ad:find("^special:") then return end
    hl.dispatch(hl.dsp.workspace.toggle_special((sp.name:gsub("^special:", ""))))
end)

-- 2026-11-13: özel alan (Super+D/T/M/R/S...) pencereleri altındaki pencereyi göstermesin: neredeyse opak
for _, ad in ipairs({ "special", "communication", "music", "todo", "sysmon" }) do
    hl.window_rule({ match = { workspace = "name:special:" .. ad }, opacity = "0.99 override 0.99 override" })
end

-- PiP penceresi yüzen + sabit kalsın (video için)
hl.window_rule({ match = { title = "Picture(-| )in(-| )[Pp]icture" }, float = true, pin = true, keep_aspect_ratio = true })

-- Uygulamaları özel alanlar ile normal alanlar arasında serbestçe taşı; son konumu hatırla
do
    local hafiza = require("utils.hafiza")
    hl.on("window.move_to_workspace", function(win, ws)
        local ad = (ws and ws.name) or (win.workspace and win.workspace.name)
        hafiza.yaz(win.class, hafiza.yer(ad))
    end)
    -- Açılışta: kullanıcı normal alana taşıdıysa özel alan kuralı onu zorla geri götürmesin
    hl.on("window.open", function(win)
        if hafiza.al(win.class) == "normal" and win.workspace and win.workspace.name:find("^special:") then
            hl.dispatch(hl.dsp.window.move({ workspace = "e+0", follow = false, window = win }))
        end
    end)
    -- Aktif pencereyi özel alana gönder: Super+Ctrl+Shift + M/D/R/T
    for tus, ad in pairs({ M = "music", D = "communication", R = "todo", T = "terminal" }) do
        hl.bind("SUPER + CTRL + SHIFT + " .. tus,
            hl.dsp.window.move({ workspace = "special:" .. ad, follow = false }),
            { description = "Pencereyi özel alana taşı: " .. ad })
    end
end

-- 2026-11-13: Super+Ctrl ile pencere yer değiştirme / taşıma kısayolları (Dux binds.lua uyumlu + grup karmaşası kapalı)
for i = 1, 10 do
    local k = i % 10
    hl.unbind("CTRL + SUPER + " .. k)
    hl.unbind("CTRL + SUPER + ALT + " .. k)
    hl.bind("CTRL + SUPER + " .. k, hl.dsp.window.move({ workspace = tostring(i) }), { description = "Pencereyi çalışma alanına taşı: " .. i })
    hl.bind("CTRL + SUPER + ALT + " .. k, hl.dsp.window.move({ workspace = tostring(i), follow = false }), { description = "Pencereyi sessizce çalışma alanına taşı: " .. i })
end
hl.unbind("CTRL + SUPER + Left")
hl.unbind("CTRL + SUPER + Right")
hl.unbind("CTRL + SUPER + Up")
hl.unbind("CTRL + SUPER + Down")
hl.bind("CTRL + SUPER + Left",  hl.dsp.window.move({ direction = "l" }), { description = "Pencereyi sola taşı / yer değiştir" })
hl.bind("CTRL + SUPER + Right", hl.dsp.window.move({ direction = "r" }), { description = "Pencereyi sağa taşı / yer değiştir" })
hl.bind("CTRL + SUPER + Up",    hl.dsp.window.move({ direction = "u" }), { description = "Pencereyi yukarı taşı / yer değiştir" })
hl.bind("CTRL + SUPER + Down",  hl.dsp.window.move({ direction = "d" }), { description = "Pencereyi aşağı taşı / yer değiştir" })
hl.bind("SUPER + CTRL + U",     hl.dsp.window.move({ workspace = "e+1" }), { description = "Pencereyi sonraki alana taşı" })
hl.bind("SUPER + CTRL + I",     hl.dsp.window.move({ workspace = "e-1" }), { description = "Pencereyi önceki alana taşı" })
hl.bind("SUPER + CTRL + Page_Down", hl.dsp.window.move({ workspace = "e+1" }), { description = "Pencereyi sonraki alana taşı" })
hl.bind("SUPER + CTRL + Page_Up",   hl.dsp.window.move({ workspace = "e-1" }), { description = "Pencereyi önceki alana taşı" })

-- 2026-11-13: XWayland ve kesirli ölçek (1.25) düzeltmesi — uygulamaların pencere içinde
-- sol-üst köşede küçük kalmasını veya bulanıklaşmasını önler
hl.config({ xwayland = { force_zero_scaling = true } })
hl.env("GDK_SCALE", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- Açılışta ve config yeniden yüklenince özel alanların döşeme düzenini otomatik uygula
-- 2026-11-13: KAPATILDI — özel düzen (lua:sol-duzen) boyutlandırmayı desteklemiyor,
-- Win+Alt+Ok çalışmıyordu. Özel alanlar artık dwindle ile döşenir.
-- hl.exec_cmd("sh -c 'for w in special:communication special:todo special:terminal; do SOL_WS=$w $HOME/.config/quickshell/sol-panel/yerlesim.sh oto >/dev/null 2>&1; done'")

-- Chrome kendi başlık çubuğundaki küçült düğmesi ve Super+Alt+M ile geri getirme
hl.bind("mouse:272", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/pencere-kucult tikla"), { release = true, non_consuming = true, description = "Chrome küçült düğmesi" })
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/pencere-kucult geri"), { description = "Küçültülen pencereyi geri getir" })

-- Super+H ile duvar kağıdı karuseli (wallpaperCarousel) aç/kapat
hl.bind("SUPER + H", hl.dsp.exec_cmd("dms ipc call wallpaperCarousel toggle"), { description = "Duvar kağıdı karuseli" })

-- 2026-11-13: Win+Alt+Ok (boyutlandır) ve Win+Shift+Ok (taşı) her düzende çalışsın.
-- Sol panelin lua:sol-duzen düzeni sabit dikdörtgen verir, resize'ı yok sayar. Bu tuşlara
-- basılınca etkin alan önce dwindle'a döndürülür (pencereler yerinde kalır), sonra işlem yapılır.
local function dwindle_e_don()
    local ws = hl.get_active_workspace()
    local w = hl.get_active_window()
    if w and w.workspace then ws = w.workspace end
    if ws and ws.tiled_layout and ws.tiled_layout:find("^lua:") then
        -- doğrudan dwindle'a geçiş hayalet hedef bırakıyor (pencereler üst üste); master üzerinden geç
        hl.workspace_rule({ workspace = ws.name, layout = "master" })
        hl.workspace_rule({ workspace = ws.name, layout = "dwindle" })
        -- sol panel config yenilenince bu düzeni geri kurmasın
        os.remove((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/sol-panel-yerlesim.json")
        return true
    end
    return false
end

-- Ok tuşu iki pencere arasındaki ayırıcı çizgiyi o yöne iter (imleç konumundan bağımsız).
-- smart_resizing=false iken dwindle göreli değeri doğrudan ayırıcının kayma miktarı olarak uygular.
local ADIM = 0.06 -- ekranın %6'sı
function PENCERE_BOYUTLA(yon)
    local w = hl.get_active_window()
    if not w or w.floating then
        if w then hl.dispatch(hl.dsp.window.resize({ x = (yon == "r" and 60) or (yon == "l" and -60) or 0, y = (yon == "d" and 60) or (yon == "u" and -60) or 0, relative = true })) end
        return
    end
    local mon = hl.get_active_monitor and hl.get_active_monitor()
    local kx, ky, kw, kh = 0, 0, 2048, 1280
    if mon and mon.width then
        local sc = mon.scale or 1
        kx, ky, kw, kh = mon.x or 0, mon.y or 0, mon.width / sc, mon.height / sc
    end
    local px, py = w.at.x or w.at[1], w.at.y or w.at[2]
    local sx, sy = w.size.x or w.size[1], w.size.y or w.size[2]
    local dx, dy = 0, 0
    if yon == "l" or yon == "r" then
        local adim = math.floor(kw * ADIM)
        local isaret = (yon == "r") and 1 or -1
        dx = isaret * adim
    else
        local adim = math.floor(kh * ADIM)
        local isaret = (yon == "d") and 1 or -1
        dy = isaret * adim
    end
    hl.dispatch(hl.dsp.window.resize({ x = dx, y = dy, relative = true }))
end

function PENCERE_BOYUT_TUSU(yon)
        if dwindle_e_don() then
            hl.timer(function() PENCERE_BOYUTLA(yon) end, { timeout = 60, type = "oneshot" })
        else
            PENCERE_BOYUTLA(yon)
        end
end
local function boyutla(yon) return function() PENCERE_BOYUT_TUSU(yon) end end

function PENCERE_TASI_TUSU(yon)
    if dwindle_e_don() then
        hl.timer(function() hl.dispatch(hl.dsp.window.move({ direction = yon })) end, { timeout = 60, type = "oneshot" })
    else
        hl.dispatch(hl.dsp.window.move({ direction = yon }))
    end
end
local function tasi(yon) return function() PENCERE_TASI_TUSU(yon) end end

-- dwindle'ın imlece göre kenar seçmesini kapat (boyutlandırma yönü tutarlı olsun)
hl.config({ dwindle = { smart_resizing = false } })

for _, k in ipairs({ "Left", "Right", "Up", "Down", "left", "right", "up", "down" }) do
    hl.unbind("SUPER + ALT + " .. k)
    hl.unbind("SUPER + SHIFT + " .. k)
end
hl.bind("SUPER + ALT + Left",  boyutla("l"), { repeating = true, description = "Pencere kenarını sola it" })
hl.bind("SUPER + ALT + Right", boyutla("r"),  { repeating = true, description = "Pencere kenarını sağa it" })
hl.bind("SUPER + ALT + Up",    boyutla("u"), { repeating = true, description = "Pencere kenarını yukarı it" })
hl.bind("SUPER + ALT + Down",  boyutla("d"),  { repeating = true, description = "Pencere kenarını aşağı it" })
hl.bind("SUPER + SHIFT + Left",  tasi("l"), { description = "Pencereyi sola taşı" })
hl.bind("SUPER + SHIFT + Right", tasi("r"), { description = "Pencereyi sağa taşı" })
hl.bind("SUPER + SHIFT + Up",    tasi("u"), { description = "Pencereyi yukarı taşı" })
hl.bind("SUPER + SHIFT + Down",  tasi("d"), { description = "Pencereyi aşağı taşı" })

-- 2026-11-13: eklentiler (~/.local/share/hypr/plugins, kaynaktan derlendi, sudo yok)
-- Hyprland güncellenince yeniden derlenmeli; derlenemezse bu satırlar yalnız uyarı verir, config bozulmaz.
-- 2026-11-27: eklenti artık açılışta betikle yükleniyor. Hyprland güncellenince
-- eski eklenti "version mismatch" verip sağ üstte hata gösteriyordu; betik uyumsuzsa yeniden derler.
hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-eklenti-derle")
end)

-- dynamic-cursors: eski PC ile aynı (varsayılan "tilt": imleç hareket yönüne eğilir)
if hl.plugin.dynamic_cursors then
    hl.config({ plugin = { dynamic_cursors = { enabled = true, mode = "tilt" } } })
end



-- Parola kasası (Vaultwarden, rbw): Super + Alt + P → seç, aktif pencereye yazar (2026-11-27)
hl.bind("SUPER + ALT + P", hl.dsp.exec_cmd("rofi-rbw"), { description = "Parola kasası: seç ve yaz" })

-- Anime4K: Jellyfin öndeyken Ctrl+0..6 modu değiştirir; tuş diğer uygulamalara da iletilir (2026-11-30, Claude)
for mod = 0, 6 do
  hl.bind("CTRL + " .. mod,
    hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/jellyfin-anime4k --aktifse " .. mod),
    { non_consuming = true, description = "Jellyfin Anime4K mod " .. mod })
end

-- 2026-12-10: Denemelik özellikler. Geri almak için bu bloğu sil.
-- 2026-12-11: VRR kapalı (0). vrr=2 tam ekrana geçişte panelin yeniden eşlenmesiyle
-- birkaç saniye siyah ekrana yol açıyordu (YouTube tam ekran). Panel zaten yalnız 60 Hz.
hl.config({ misc = { vrr = 0 } })
