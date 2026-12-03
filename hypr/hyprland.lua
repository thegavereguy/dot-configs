-- Hyprland config. When this file exists Hyprland uses it instead of
-- hyprland.conf, and a running Hyprland picks it up only after logging in again.
-- Reference: https://wiki.hypr.land/configuring/
-- The Lua API: example/hyprland.lua and src/config/lua/ in ~/source/all-hyprland/Hyprland

local mainMod = "SUPER"

----------------
--- MONITORS ---
----------------

hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = "1" })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = "1" })
-- AOC-specific rule; kept last so it overrides the generic HDMI-A-1 rule when the AOC is plugged in
hl.monitor({ output = "desc:AOC 24G2W1G4", mode = "1920x1080@144", position = "0x-1080", scale = "1" })

for ws = 1, 5 do
	hl.workspace_rule({ workspace = tostring(ws), monitor = "eDP-1" })
end
for ws = 6, 10 do
	hl.workspace_rule({ workspace = tostring(ws), monitor = "HDMI-A-1" })
end

-----------------
--- AUTOSTART ---
-----------------

-- Hyprland's built-in XWayland crashed at login; xwayland-satellite provides :0 instead.
hl.config({ xwayland = { enabled = false } })

-- KDE/Qt apps take the colour scheme from kdeglobals (Gruvbox, from
-- ~/.local/share/color-schemes) only through KDE's Qt platform plugin. Without
-- it, KDE apps pick their built-in Breeze Light or Dark instead.
hl.env("QT_QPA_PLATFORMTHEME", "kde")

hl.on("hyprland.start", function()
	hl.exec_cmd("xwayland-satellite")

	-- With XWayland disabled, Hyprland unsets DISPLAY while starting up, so X11
	-- apps launched later die with "Cannot open display" (e.g. AnyDesk SIGABRT).
	-- Put it back before starting anything else, so everything from here on
	-- inherits it; the session environment gets it below.
	hl.env("DISPLAY", ":0")

	hl.exec_cmd("waybar & hyprpaper & swaync & hypridle")

	-- systemd session / xdg-desktop-portal: Hyprland is started outside a systemd
	-- session, so graphical-session.target stays inactive and xdg-desktop-portal
	-- refuses to start (Requisite=graphical-session.target); Flatpak GTK dialogs
	-- and file pickers then silently do nothing. hyprland-session.target pulls the
	-- target in. In order: export the environment to systemd and D-Bus, bring up
	-- the session target (which also starts hyprpolkitagent via
	-- graphical-session.target), then start the portal.
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE DISPLAY QT_QPA_PLATFORMTHEME"
			.. " && systemctl --user start hyprland-session.target"
			.. " && systemctl --user start hyprpolkitagent.service xdg-desktop-portal.service"
	)
end)

---------------
--- PLUGINS ---
---------------

-- Workspace overview. Not installed with hyprpm: built against the exact running
-- Hyprland by scripts/build-hyprexpo.sh -- re-run it after every Hyprland upgrade.
hl.plugin.load(os.getenv("HOME") .. "/.local/lib/hyprland-plugins/hyprexpo.so")

-- Hyprland loads plugins after reading this file, then reads it again. hyprexpo's
-- options (and hl.plugin.hyprexpo) only exist on that second pass; setting them
-- on the first would just flash "unknown config key" errors.
if hl.plugin.hyprexpo then
	-- Gruvbox, matching Waybar (#282828 background, #e07123 accent) and the flat look
	hl.config({
		plugin = {
			hyprexpo = {
				bg_col = "rgb(1d2021)",
				border_color_current = "rgb(e07123)", -- the workspace you're on (Waybar's accent)
				border_color_focus = "rgb(fabd2f)", -- keyboard selection (gruvbox yellow)
				border_color_hover = "rgb(fac29a)", -- mouse hover (Waybar's hover colour)
				label_font_family = "JetBrainsMono Nerd Font",
				label_font_bold = 1,
				label_bg_shape = "square",
				label_bg_color = "rgba(282828e6)",
				label_color_default = "rgb(ebdbb2)",
				label_color_hover = "rgb(fac29a)",
				label_color_focus = "rgb(fabd2f)",
				label_color_current = "rgb(e07123)",
				cancel_key = "escape, q",
			},
		},
	})
end

-- The plugin's actions, for binds. Looked up when the key is pressed, because
-- hl.plugin.hyprexpo doesn't exist yet the first time this file is read.
local function expo(fn, arg)
	return function()
		hl.plugin.hyprexpo[fn](arg)
	end
end

---------------------
--- LOOK AND FEEL ---
---------------------

hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 0,
		layout = "dwindle",
	},

	decoration = {
		rounding = 0,
	},

	animations = {
		enabled = false,
	},

	dwindle = {
		preserve_split = true,
	},

	misc = {
		disable_hyprland_logo = true,
		force_default_wallpaper = -1,
	},
})

-------------
--- INPUT ---
-------------

hl.config({
	input = {
		kb_layout = "gb",
		follow_mouse = 1,
		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification

		touchpad = {
			natural_scroll = false,
		},
	},
})

--------------------
--- WINDOW RULES ---
--------------------

-- Ignore app maximize requests so a stale toolkit "maximized" state (e.g. kitty
-- restoring window-state from ~/.cache/kitty/main.json) cannot break tiling.
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

----------------
--- KEYBINDS ---
----------------

-- Apps
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("dolphin"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t"))

-- Window / session management
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" })) -- keeps waybar
hl.bind(mainMod .. " + D", hl.dsp.window.pseudo()) -- dwindle
hl.bind(mainMod .. " + S", hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mainMod .. " + SHIFT + Delete", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exit())

-- Screenshot a region to the clipboard
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))

-- Move focus (mainMod + hjkl) and windows (mainMod + SHIFT + hjkl)
for key, direction in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Switch workspaces (mainMod + 1-0) and move the active window to one (mainMod + SHIFT + 1-0)
for ws = 1, 10 do
	local key = ws % 10 -- workspace 10 is on key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- Scratchpad
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

-- Workspace overview (hyprexpo plugin)
hl.bind(mainMod .. " + TAB", expo("expo", "toggle"))

-- Inside the overview: hyprexpo switches to this submap while it's open, so the
-- normal binds don't apply until it closes. Escape or q cancels and 1-9/0 jump
-- straight to a workspace (both handled by the plugin itself).
hl.define_submap("hyprexpo", function()
	for key, direction in pairs({
		h = "left",
		j = "down",
		k = "up",
		l = "right",
		left = "left",
		down = "down",
		up = "up",
		right = "right",
	}) do
		hl.bind(key, expo("kb_focus", direction))
	end
	hl.bind("Return", expo("kb_confirm"))
	hl.bind(mainMod .. " + TAB", expo("expo", "toggle"))
end)

-- Scroll through existing workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Volume (capped at 100%), with a feedback sound
local function withSound(cmd)
	return hl.dsp.exec_cmd(cmd .. ' && canberra-gtk-play -i audio-volume-change -d "change volume"')
end
hl.bind("XF86AudioRaiseVolume", withSound("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", withSound("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", withSound("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", withSound("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Media
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 10%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d intel_backlight set 10%-"), { locked = true, repeating = true })
