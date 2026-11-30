-- Hyprland (0.57+, Lua config) using the scrolling layout.
-- Keybinds mirror config/mango and config/niri. Tags 1-9 map to workspaces 1-9.

hl.monitor({ output = "DP-1",  mode = "2560x1080@60", position = "1536x0",  scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x300",   scale = 1.25 })

hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
    hl.exec_cmd("fcitx5 -d")
end)

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XCURSOR_THEME", "Remus-White")
hl.env("XCURSOR_SIZE", "30")
-- GUI apps (T3 Code, etc.) do not read shell rc files, so set these here
local home = os.getenv("HOME")
hl.env("PATH", home .. "/.local/bin:" .. home .. "/.cargo/bin:" .. os.getenv("PATH"))
hl.env("EDITOR", "nvim")
hl.env("TERMINAL", "kitty")
hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("SDL_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")

hl.config({
    general = {
        layout = "scrolling",
        gaps_in = 4,
        gaps_out = 4,
        border_size = 2,
        col = {
            active_border = "rgba(5f875fff)",
            inactive_border = "rgba(78824bff)",
        },
    },
    decoration = { rounding = 12 },
    scrolling = {
        column_width = 0.8,
        focus_fit_method = 1,
        follow_focus = true,
    },
    input = {
        kb_layout = "br",
        kb_variant = "thinkpad",
        touchpad = { natural_scroll = true },
    },
})

-- External ABNT2 keyboards use the plain br layout
for _, name in ipairs({
    "dell-kb216-wired-keyboard",
    "dell-kb216-wired-keyboard-system-control",
    "dell-kb216-wired-keyboard-consumer-control",
}) do
    hl.device({ name = name, kb_layout = "br", kb_variant = "" })
end

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local mod = "SUPER"
local function bind(keys, dsp, opts) hl.bind(keys, dsp, opts) end
local function layout(msg) return hl.dsp.layout(msg) end

-- Application launchers
bind(mod .. " + T", hl.dsp.exec_cmd("kitty"))
bind(mod .. " + Return", hl.dsp.exec_cmd("kitty"))

-- Window management
bind(mod .. " + Q", hl.dsp.window.close())
bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(mod .. " + A", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + SHIFT + E", hl.dsp.exit())

-- Focus navigation (arrows and hjkl)
bind(mod .. " + Tab", hl.dsp.window.cycle_next({ next = true }))
bind(mod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))
for key, dir in pairs({ left = "l", h = "l", right = "r", l = "r", up = "u", k = "u", down = "d", j = "d" }) do
    bind(mod .. " + " .. key, layout("focus " .. dir))
    bind(mod .. " + SHIFT + " .. key, layout("movewindowto " .. dir))
end

-- Window size
bind(mod .. " + minus", layout("colresize -0.05"), { repeating = true })
bind(mod .. " + equal", layout("colresize +0.05"), { repeating = true })
bind(mod .. " + R", layout("colresize +conf"))

-- Monitor navigation
for key, dir in pairs({ left = "left", h = "left", right = "right", l = "right" }) do
    bind(mod .. " + ALT + " .. key, hl.dsp.focus({ monitor = dir }))
    bind(mod .. " + ALT + SHIFT + " .. key, hl.dsp.window.move({ monitor = dir }))
end

-- Workspaces 1-9
for i = 1, 9 do
    bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Voice dictation (xhisper toggle)
bind("ALT + SHIFT + D", hl.dsp.exec_cmd("xhisper"))

-- Noctalia
bind(mod .. " + space", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
bind(mod .. " + S", hl.dsp.exec_cmd("noctalia msg panel-toggle control-center"))
bind(mod .. " + comma", hl.dsp.exec_cmd("noctalia msg settings-toggle"))
bind(mod .. " + CTRL + Q", hl.dsp.exec_cmd("noctalia msg session lock-and-suspend"))
bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("noctalia msg screenshot-region"))

-- Media keys
local media = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), media)
bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), media)
bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), { locked = true })
bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), media)
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), media)
