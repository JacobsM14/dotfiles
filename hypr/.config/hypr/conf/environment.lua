-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

-- Adwaita es un tema XCursor (no hyprcursor): Hyprland usa XCURSOR_* como fallback.
-- Si cambias el cursor, cámbialo también en gsettings (cursor-theme / cursor-size) para GTK.
hl.env("XCURSOR_THEME", "Adwaita")      -- o "Bibata-Modern-Classic"
hl.env("XCURSOR_SIZE", "20")
