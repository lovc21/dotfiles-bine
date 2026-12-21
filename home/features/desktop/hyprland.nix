{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.features.desktop.hyprland;
in
{
  options.features.desktop.hyprland.enable = mkEnableOption "hyprland config";

  config = mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      configType = "lua";
      extraConfig = ''
        local mainMod = "SUPER"
        local dell4k = "desc:Dell Inc. DELL SE3223Q 9ZHSKK3"
        local dellPortrait = "desc:Dell Inc. DELL P2425H 2XXWX34"

        hl.monitor({ output = "eDP-1", mode = "2880x1920@120", position = "0x0", scale = 2 })
        hl.monitor({ output = dell4k, mode = "3840x2160@60", position = "1440x0", scale = 1 })
        hl.monitor({ output = dellPortrait, mode = "1920x1080@100", position = "5280x0", scale = 1, transform = 3 })
        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

        hl.env("GTK_THEME", "Tokyonight-Dark")

        hl.on("hyprland.start", function()
          hl.exec_cmd("hyprpaper")
          hl.exec_cmd("hypridle")
          hl.exec_cmd("nm-applet --indicator")
          hl.exec_cmd([[wl-paste -p -t text --watch clipman store -P --histpath="~/.local/share/clipman-primary.json"]])
        end)

        hl.config({
          xwayland = {
            force_zero_scaling = true,
          },
          input = {
            kb_layout = "us,si",
            kb_variant = "",
            kb_model = "",
            kb_rules = "",
            kb_options = "grp:alt_shift_toggle",
            follow_mouse = 1,
            sensitivity = 0,
            touchpad = {
              natural_scroll = true,
            },
          },
          general = {
            gaps_in = 5,
            gaps_out = 10,
            border_size = 2,
            layout = "dwindle",
            allow_tearing = true,
          },
          decoration = {
            rounding = 10,
            active_opacity = 0.95,
            inactive_opacity = 0.85,
            blur = {
              enabled = true,
              size = 5,
              passes = 3,
              new_optimizations = true,
            },
            shadow = {
              enabled = true,
              range = 60,
              offset = "1 2",
              render_power = 3,
              scale = 0.97,
            },
          },
          animations = {
            enabled = true,
          },
          dwindle = {
            preserve_split = true,
          },
        })

        hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

        hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
        hl.curve("linear", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })
        hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
        hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
        hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
        hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
        hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

        local function exec(keys, cmd)
          hl.bind(keys, hl.dsp.exec_cmd(cmd))
        end

        exec(mainMod .. " + return", "ghostty")
        exec(mainMod .. " + t", "ghostty")
        exec(mainMod .. " + o", "nautilus")
        exec(mainMod .. " + b", "firefox")
        exec(mainMod .. " + N", "networkmanager_dmenu")
        exec(mainMod .. " + Escape", "wlogout -p layer-shell")
        exec(mainMod .. " + D", "wofi --show drun --allow-images")
        exec(mainMod .. " + R", "wofi --show run")
        exec(mainMod .. " + SHIFT + L", "loginctl lock-session")
        exec("Print", [[f="$HOME/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"; grim -g "$(slurp)" "$f" && wl-copy < "$f"]])
        exec(mainMod .. " + Print", [[f="$HOME/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"; grim "$f" && wl-copy < "$f"]])

        hl.bind(mainMod .. " + q", hl.dsp.window.close())
        hl.bind(mainMod .. " + M", hl.dsp.exit())
        hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
        hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
        hl.bind(mainMod .. " + Space", hl.dsp.window.float({ action = "toggle" }))
        hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
        hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

        for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down", h = "left", l = "right", k = "up", j = "down" }) do
          hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
        end

        for i = 1, 10 do
          local key = i % 10
          hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
          hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
        end

        hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
        hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
        hl.bind("CTRL + ALT + left", hl.dsp.focus({ workspace = "m-1" }))
        hl.bind("CTRL + ALT + right", hl.dsp.focus({ workspace = "m+1" }))

        hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
        hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

        hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
        hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 5%+"), { locked = true, repeating = true })
        hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"), { locked = true, repeating = true })
        hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
        hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

        local function rule(match, props)
          props.match = match
          hl.window_rule(props)
        end

        for _, class in ipairs({ "file_progress", "confirm", "dialog", "download", "notification", "error", "splash", "confirmreset", "Lxappearance", "wofi", "dunst", "viewnior", "feh", "pavucontrol-qt", "pavucontrol", "file-roller" }) do
          rule({ class = "(" .. class .. ")" }, { float = true })
        end
        for _, title in ipairs({ "Open File", "branchdialog", "wlogout", "Media viewer", "Volume Control", "Picture-in-Picture" }) do
          rule({ title = "(" .. title .. ")" }, { float = true })
        end

        rule({ class = "(wofi)" }, { animation = "none" })
        rule({ class = "(wlogout)" }, { fullscreen = true })
        rule({ title = "(wlogout)" }, { fullscreen = true })
        rule({ class = "(mpv)" }, { idle_inhibit = "focus" })
        rule({ class = "(firefox)" }, { idle_inhibit = "fullscreen" })
        rule({ title = "(Volume Control)" }, { size = "800 600", move = "75 44%" })
        rule({ class = "(firefox)" }, { workspace = "2", opacity = "1.0" })
        rule({ class = "(brave-browser)" }, { workspace = "2", opacity = "1.0" })
        rule({ class = "(Slack)" }, { workspace = "3" })
        rule({ class = "(discord)" }, { workspace = "4" })
        rule({ class = "(spotify)" }, { workspace = "5" })
        rule({ class = "^(libreoffice.*|soffice)$" }, { opacity = "1.0" })
        rule({ class = "^(steam)$", title = "^()$" }, { stay_focused = true, min_size = "1 1" })
        rule({ class = "^(steam)$" }, { tile = true, fullscreen = true })
        rule({ class = "^(cs2)$" }, { workspace = "5", fullscreen = true, immediate = true })
        rule({ title = "^(Picture-in-Picture)$" }, { float = true, pin = true, move = "75% 75%", size = "25% 25%" })

        hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
        hl.workspace_rule({ workspace = "2", monitor = dell4k, default = true })
        hl.workspace_rule({ workspace = "3", monitor = dellPortrait, default = true })
        hl.workspace_rule({ workspace = "4", monitor = "eDP-1" })
        hl.workspace_rule({ workspace = "5", monitor = dell4k })
        hl.workspace_rule({ workspace = "6", monitor = dellPortrait })
        hl.workspace_rule({ workspace = "7", monitor = "eDP-1" })
        hl.workspace_rule({ workspace = "8", monitor = dell4k })
        hl.workspace_rule({ workspace = "9", monitor = dellPortrait })
      '';
    };

    home.packages = with pkgs; [
      hyprpaper
      hypridle
      hyprlock
      brightnessctl
      playerctl
    ];
  };
}
