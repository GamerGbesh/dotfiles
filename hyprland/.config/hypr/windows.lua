-- Suppress maximize requests from all windows
hl.window_rule({
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix XWayland drag issues (empty class+title+xwayland is sufficient to identify unmanaged windows)
hl.window_rule({
	match = { class = "^$", title = "^$", xwayland = true },
	no_focus = true,
})

-- hyprland-run: float and position near bottom-left
-- move takes a space-separated string; monitor_h is a supported variable
hl.window_rule({
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

hl.window_rule({
	match = { class = "firefox", title = "Picture-in-Picture" },
	float = true,
	pin = true,
	size = { 420, 300 },
	move = { "1490", "770" },
})

hl.layer_rule({
	match = "waybar",
	blur = true,
})

hl.window_rule({
	match = { class = "waypaper" },
	float = true,
	center = true,
})

hl.window_rule({
	match = { class = "dev.zed.Zed", title = "Zed — Settings" },
	float = true,
	center = true,
	size = { 1600, 1000 },
})

hl.window_rule({
	match = { class = "com.app.bluetui" },
	float = true,
	center = true,
	size = { 700, 600 },
})

hl.window_rule({
	match = { class = "edit68k.exe" },
	float = false,
})

hl.window_rule({
	match = { class = "org.mozilla.Thunderbird", title = [[^Write.*]] },
	float = true,
	center = true,
	size = { 700, 600 },
})

hl.window_rule({
	match = { class = "thunar", title = [[^Rename.*]] },
	float = true,
	size = { 200, 100 },
	move = { "(cursor_x-(window_w*0.5))", "(cursor_y-(window_h*0.5))" },
})

hl.window_rule({
	match = { class = "dev.zed.Zed" },
	opacity = 0.95,
})

hl.window_rule({
	match = { class = "thunar", title = "File Operation Progress" },
	float = true,
	size = { 600, 500 },
	center = true,
})

hl.layer_rule({
	match = { title = "noctalia", namespace = "noctalia-background-.*$" },
	ignore_alpha = 0.5,
	blur = true,
	blur_popups = true,
})

hl.workspace_rule({ workspace = "1", layout = "master" })

-- Zoom (XWayland): its toolbars, toasts and menus are all separate windows.
-- Float everything, then tile only the two real windows (later rules win).
local zoom = "^([Zz]oom.*|cpthost)$"

hl.window_rule({
	match = { class = zoom },
	float = true,
	no_anim = true,
	no_blur = true,
	no_shadow = true,
	border_size = 0,
	rounding = 0,
	opacity = "1.0 override 1.0 override",
})

hl.window_rule({
	match = { class = zoom, initial_title = "^(Meeting|Zoom Meeting|Zoom Workplace.*)$" },
	float = false,
})

-- Notification toasts and mini video: don't steal focus when they appear
hl.window_rule({
	match = { class = zoom, title = "^(zoom|zoom_linux_float_.*|share_toolbar_notifywnd)$" },
	no_initial_focus = true,
})

-- Screen-share controls: follow you to every workspace so "Stop Share" stays reachable
hl.window_rule({
	match = { class = zoom, title = "^as_toolbar$" },
	float = true,
	pin = true,
})

-- Frame drawn around the shared screen: must not swallow clicks
hl.window_rule({
	match = { class = zoom, title = "^cpt_frame_window$" },
	no_focus = true,
})

hl.window_rule({
	match = { class = "scrcpy" },
	float = true,
	move = { "1630", "50" },
	size = { 282, 611 },
})

-- Teams compact meeting view: float it, small. It opens titled "Teams for Linux" and is
-- renamed afterwards, and float rules only apply on open, so watch the title instead.
-- Floats once per window, so it can still be tiled manually afterwards.
local teams_floated = {}
hl.on("window.title", function(w)
	if not w or w.class ~= "teams-for-linux" or teams_floated[w.stable_id] then
		return
	end
	if w.title:find("^Meeting compact view") then
		teams_floated[w.stable_id] = true
		local win = "address:" .. w.address
		hl.dispatch(hl.dsp.window.float({ action = "enable", window = win }))
		hl.dispatch(hl.dsp.window.resize({ x = 420, y = 300, window = win }))
	end
end)
