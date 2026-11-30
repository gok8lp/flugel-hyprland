return {
    terminal             = "ghostty",     -- 2026-11-29: kitty kaldırıldı (önce: kitty)
    cursorTheme          = "Qogir-cursors", -- eski PC ile aynı (Qogir, ~/.local/share/icons)
    touchpadScrollFactor = 1.0,
    kbCloseWindow        = { "SUPER + Q", "ALT + F4" },
    audioSettings        = "pavucontrol",
    editor               = "eclipse",
    browser              = os.getenv("HOME") .. "/.local/bin/google-chrome-stable", -- Intel VA-API sarmalayıcısı
    sleepGestureCmd      = "systemctl suspend", -- bu PC'de hibernate için swap yok (sadece zram)
    singleWindowGapsOut  = 6,
    windowGapsOut        = 6,
    windowGapsIn         = 3,
}
