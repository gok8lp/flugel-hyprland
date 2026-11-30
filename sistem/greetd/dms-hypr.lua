-- Giriş ekranı (greeter) Hyprland ayarı. Claude, 2026-11-26:
-- NumLock açık başlasın, klavye Türkçe olsun.
-- Launcher greeter'ı bu dosyanın sonuna kendisi ekler.

hl.env("DMS_RUN_GREETER", "1")

hl.config({
	misc = {
		disable_hyprland_logo = true,
	},
	input = {
		kb_layout = "tr,us",
		kb_options = "grp:alt_shift_toggle",
		numlock_by_default = true,
	},
})
