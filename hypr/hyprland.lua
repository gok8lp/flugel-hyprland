-- Hyprland ayarı. Arayüz: Dux Modular Shell (dms), en sondaki dms.* dosyalarıyla bağlı.
local home = os.getenv("HOME")
local hypr = home .. "/.config/hypr"

-- Renk şeması yoksa varsayılanı kopyala
do
    local f = io.open(hypr .. "/scheme/current.lua")
    if f then f:close() else
        local i = io.open(hypr .. "/scheme/default.lua"); local o = io.open(hypr .. "/scheme/current.lua", "w")
        if i and o then o:write(i:read("*a")) end
        if i then i:close() end; if o then o:close() end
    end
end

-- Kullanıcı değişkenleri (eski hypr-vars.lua)
do
    local ok, overrides = pcall(require, "user-vars")
    if ok and type(overrides) == "table" then
        local vars = require("variables")
        for k, v in pairs(overrides) do vars[k] = v end
    end
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.animations")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.gestures")
require("hyprland.keybinds")

-- Kişisel ayarlar (eski hypr-user.lua)
require("user")

-- Dux Modular Shell: tema renkleri, imleç, pencere kuralları ve Ayarlar'dan eklenen kısayollar.
-- (dms/layout.lua ve dms/binds.lua bilerek dahil edilmedi: kendi boşluk/kenar ayarların ve kısayolların korunuyor.)
require("dms.colors")
require("dms.cursor")
require("dms.windowrules")
require("dms.binds-user")
require("dms.outputs")
require("dms.input")
