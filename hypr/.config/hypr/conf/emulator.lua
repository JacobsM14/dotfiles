-- Emulador de Android: siempre estrecho (20 %) dentro del tiling, sin afectar a otras ventanas

local function is_emulator(w)
	if not w then
		return false
	end
	return (w.title or ""):find("Android Emulator") or (w.class or ""):find("[Ee]mulator")
end

-- splitratio se aplica a la ventana de la izquierda/arriba:
-- emulador a la izquierda/arriba -> 0.4 ; a la derecha/abajo -> 1.6
local RATIO = { l = "0.4", u = "0.4", r = "1.6", d = "1.6" }

local function move(dir)
	hl.dispatch(hl.dsp.window.move({ direction = dir }))
	if is_emulator(hl.get_active_window()) then
		hl.dispatch(hl.dsp.layout("splitratio " .. RATIO[dir] .. " exact"))
	end
end

-- Al abrirse: enfocarlo, mandarlo a la derecha y dejarlo al 20 %
hl.on("window.open", function(w)
	if not is_emulator(w) or w.floating then
		return
	end
	hl.dispatch(hl.dsp.focus({ window = "address:" .. w.address }))
	move("r")
end)

return { move = move }
