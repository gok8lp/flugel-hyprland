local scheme = require("scheme.current")

hl.config({
    misc = {
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,

        disable_hyprland_logo        = true,
        force_default_wallpaper      = 0,

        on_focus_under_fullscreen    = 2,
        allow_session_lock_restore   = true,
        middle_click_paste           = false,
        focus_on_activate            = true,
        session_lock_xray            = true,

        mouse_move_enables_dpms      = true,
        key_press_enables_dpms       = true,

        -- 2026-11-17 (Claude): açılışta duvar kağıdı yüklenene kadar beyaz yerine koyu (duvar kağıdı ortalaması)
        background_color             = "rgb(1e1d21)",
    },

    debug = {
        error_position = 1
    }
})
