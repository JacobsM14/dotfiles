-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
--  HYPRLAND CONFIG                                       --
--  Cada sección está en ~/.config/hypr/conf/             --
--  https://wiki.hypr.land/configuring/                   --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

require("conf.monitors")
require("conf.environment")
require("conf.autostart")
require("conf.input")
require("conf.appearance")
require("conf.keybinds")
require("conf.windowrules")
require("conf.permissions")

-- COLORS (siempre el último, para que el tema activo gane)
require("colors")
