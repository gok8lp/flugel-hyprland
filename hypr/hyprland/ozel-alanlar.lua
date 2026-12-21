-- 2026-11-13: Özel uygulama alanları, döşeme yerleşimleri, açılışta otomatik başlatma ve kısayollar.
-- Alanların içeriği ~/.config/hypr/toggles.json dosyasında.
-- Hiçbir pencere yüzen yapılmaz; hepsi kendi alanında döşenir (dwindle).

local fn = require("utils.functions")

local function dose_kural(sinif)
    hl.window_rule({ match = { class = sinif }, float = false })
end

dose_kural("^([Ss]potify)$")
dose_kural("^(com\\.rtosta\\.zapzap)$")
dose_kural("^(org\\.telegram\\.desktop)$")
dose_kural("^(discord)$")
dose_kural("^(md\\.obsidian\\.Obsidian|obsidian)$")
dose_kural("^(chrome-www\\.notion\\.so__home-Default)$")  -- 2026-11-27: AppFlowy yerine Notion
dose_kural("^(com\\.mitchellh\\.ghostty)$")
dose_kural("^([Tt]erminator)$")

-- Super+A: tüm uygulamaların ızgarası
hl.unbind("SUPER + A")
hl.bind("SUPER + A", hl.dsp.exec_cmd("dms ipc call launcher toggleWith apps"), { description = "Tüm uygulamalar" })

-- Alt+Tab: tüm çalışma alanlarındaki pencereler arasında sırayla geç (sona gelince başa döner)
hl.unbind("ALT + TAB")
hl.bind("ALT + TAB", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/pencere-dongu"), { description = "Sıradaki pencereye geç" })
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/pencere-dongu geri"), { description = "Önceki pencereye geç" })

-- 2026-11-29 (Claude, Gökalp kararı): Açılışta alan uygulamaları BAŞLATILMAZ (RAM/pil).
-- Super+D/M/R'ye ilk basışta fn.toggle eksik uygulamaları kendisi açar.
-- Eski davranışa dönmek için aşağıdaki satırların yorumunu kaldır.
-- hl.on("hyprland.start", function()
--     hl.exec_cmd("sleep 4 && " .. os.getenv("HOME") .. "/.local/bin/alanlari-baslat")
-- end)

for tus, ad in pairs({ ["SUPER + M"] = "music", ["SUPER + D"] = "communication", ["SUPER + R"] = "todo" }) do
    hl.unbind(tus)
    hl.bind(tus, fn.toggle(ad), { description = "Özel alan: " .. ad })
end

-- 2026-11-15: Super+T artık özel alan değil; Terminator'ı normal pencere olarak açar (Super+W'deki Chrome gibi).
hl.unbind("SUPER + T")
hl.bind("SUPER + T", hl.dsp.exec_cmd("terminator"), { description = "Terminal (Terminator)" })

-- 2026-11-29 (Claude): Özel alan kuralları artık "silent" (açılışta ekranda belirip kapanmasın).
-- Açılıştan 40 sn sonra elle açılan bir alan uygulaması (ör. menüden Telegram) gizli kalmasın: alanını göster.
do
    local baslangic = os.time()
    hl.on("window.open", function(win)
        if os.time() - baslangic < 40 then return end
        local ws = win.workspace and win.workspace.name or ""
        if not ws:find("^special:") then return end
        local sp = hl.get_active_special_workspace()
        if sp and sp.name == ws then return end
        hl.dispatch(hl.dsp.workspace.toggle_special((ws:gsub("^special:", ""))))
    end)
end

-- 2026-11-29 (Claude): Chrome / Claude masaüstü kendi büyüt düğmesiyle büyüyünce geri küçülmüyordu
-- (döşenmiş pencereyi büyütülmüş sanıyorlar). Uygulamanın isteğini yok say; düğme tıklamasını
-- ~/.local/bin/pencere-kucult (tikla) yakalayıp Hyprland büyüt/geri al geçişi yapar.
hl.window_rule({ match = { class = "^(google-chrome|Google-chrome|chromium|com\\.anthropic\\.Claude)$" }, suppress_event = "maximize" })

-- 2026-11-29 (Claude): arka-uyut gizli alandaki uygulamaları dondurduğu için Hyprland'in
-- "Application Not Responding" penceresi yanlış alarm veriyordu. Kapalı; kilitlenen uygulama Super+Q ile kapatılır.
hl.config({ misc = { enable_anr_dialog = false } })
