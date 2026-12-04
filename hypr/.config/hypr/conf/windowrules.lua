--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

hl.layer_rule({
	name = "rofi-blur",
	match = { namespace = "rofi" },
	blur = true,
	ignore_alpha = 0.1,
})

-- Emulador de Android: al abrirse en tiling, deja la ventana de la izquierda al 80 %
hl.on("window.open", function(win)
	local title = win.title or ""
	local class = win.class or ""
	if title:find("Android Emulator") or class:find("[Ee]mulator") then
		hl.dispatch(hl.dsp.focus({ window = "address:" .. win.address }))
		hl.dispatch(hl.dsp.layout("splitratio 0.4 exact"))
	end
end)
