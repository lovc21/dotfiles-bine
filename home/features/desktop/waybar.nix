{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.features.desktop.waybar;
  spotify = "${pkgs.playerctl}/bin/playerctl -p spotify";
  dell4k = "Dell Inc. DELL SE3223Q 9ZHSKK3";
  dellPortrait = "Dell Inc. DELL P2425H 2XXWX34";

  wttrbar = "${pkgs.coreutils}/bin/timeout 20 ${pkgs.wttrbar}/bin/wttrbar";

  common = {
    layer = "top";
    position = "top";
  };

  modules = {
    "hyprland/workspaces" = {
      on-click = "activate";
      format = " {name} ";
      on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
      on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
      persistent-workspaces = {
        "1" = [ ];
        "2" = [ ];
        "3" = [ ];
        "4" = [ ];
        "5" = [ ];
      };
    };

    mpris = {
      player = "spotify";
      format = "󰝚  {title} — {artist}";
      format-paused = "󰏤  {title} — {artist}";
      tooltip-format = "{title}\n{artist}\n{album}";
      title-len = 30;
      artist-len = 20;
      on-click = "${spotify} play-pause";
      on-scroll-up = "${spotify} next";
      on-scroll-down = "${spotify} previous";
      on-click-right = "spotify";
    };

    "hyprland/language" = {
      format = "󰌌 <span text_transform='uppercase'>{short}</span>";
      keyboard-name = "keyd-virtual-keyboard";
      tooltip-format = "{long}";
      on-click = "${pkgs.writeShellScript "toggle-layout" ''
        i=$(hyprctl -j devices | ${pkgs.jq}/bin/jq '.keyboards[] | select(.main==true) | .active_layout_index')
        hyprctl switchxkblayout all $(( 1 - i ))
      ''}";
    };

    "custom/weather" = {
      exec = "${wttrbar} --custom-indicator '{ICON} {weatherDesc}, {temp_C}°C, {areaName}'";
      return-type = "json";
      hide-empty-text = true;
      interval = 900;
      on-click = "xdg-open https://wttr.in";
    };

    "custom/weather#short" = {
      exec = "${wttrbar} --custom-indicator '{ICON} {temp_C}°C'";
      return-type = "json";
      hide-empty-text = true;
      interval = 900;
      on-click = "xdg-open https://wttr.in";
    };

    "custom/aibar" = {
      exec = "${pkgs.ai-usagebar}/bin/ai-usagebar --format '{vendor_short} {session_pct}%'";
      return-type = "json";
      interval = 300;
      tooltip = true;
      on-click = "ghostty -e ${pkgs.ai-usagebar}/bin/ai-usagebar-tui";
      on-scroll-up = "${pkgs.ai-usagebar}/bin/ai-usagebar --cycle-next";
      on-scroll-down = "${pkgs.ai-usagebar}/bin/ai-usagebar --cycle-prev";
    };

    cpu = {
      interval = 5;
      format = " {usage}%";
      max-length = 10;
      on-click = "ghostty -e htop";
    };

    memory = {
      interval = 10;
      format = " {percentage}%";
      format-alt = "  {used:0.1f}G / {total:0.1f}G";
      max-length = 15;
      on-click = "ghostty -e htop";
    };

    temperature = {
      hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
      input-filename = "temp1_input";
      critical-threshold = 90;
      format = " {temperatureC}°C";
      format-critical = " {temperatureC}°C";
      interval = 5;
    };

    disk = {
      interval = 30;
      format = "  {percentage_used}%";
      format-alt = "  {used} / {total}";
      path = "/";
    };

    backlight = {
      device = "amdgpu_bl1";
      format = "{icon} {percent}%";
      format-icons = [
        ""
        ""
        ""
        ""
        ""
        ""
        ""
        ""
        ""
      ];
      on-scroll-up = "brightnessctl set 5%+";
      on-scroll-down = "brightnessctl set 5%-";
    };

    tray = {
      icon-size = 14;
      spacing = 10;
    };

    clock = {
      format = "  {:%H:%M}";
      format-alt = "  {:%A, %B %d, %Y (%R)}";
      tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
      calendar = {
        mode = "year";
        mode-mon-col = 3;
        weeks-pos = "right";
        on-scroll = 1;
        format = {
          months = "<span color='#c0caf5'><b>{}</b></span>";
          days = "<span color='#565f89'><b>{}</b></span>";
          weeks = "<span color='#7aa2f7'><b>W{}</b></span>";
          weekdays = "<span color='#ff9e64'><b>{}</b></span>";
          today = "<span color='#f7768e'><b><u>{}</u></b></span>";
        };
      };
    };

    network = {
      format-wifi = "  {signalStrength}%";
      format-ethernet = "󰈀 {ipaddr}";
      format-disconnected = "󰖪 ";
      format-alt = " {bandwidthDownBits}   {bandwidthUpBits}";
      tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}\n {bandwidthDownBits}   {bandwidthUpBits}";
      tooltip-format-ethernet = "{ifname}\n{ipaddr}\n {bandwidthDownBits}   {bandwidthUpBits}";
      interval = 5;
      on-click-right = "networkmanager_dmenu";
    };

    pulseaudio = {
      format = "{icon} {volume}%";
      format-muted = "󰝟 ";
      format-icons = {
        headphone = " ";
        hands-free = " ";
        headset = " ";
        phone = " ";
        portable = " ";
        car = " ";
        default = [
          " "
          " "
          " "
        ];
      };
      on-click = "pavucontrol";
      on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      scroll-step = 5;
    };

    battery = {
      states = {
        good = 95;
        warning = 30;
        critical = 15;
      };
      format = "{icon} {capacity}%";
      format-charging = "󰂄 {capacity}%";
      format-plugged = "󱘖 {capacity}%";
      format-alt = "{icon} {time}";
      format-icons = [
        "󰁺"
        "󰁻"
        "󰁼"
        "󰁽"
        "󰁾"
        "󰁿"
        "󰂀"
        "󰂁"
        "󰂂"
        "󰁹"
      ];
      tooltip-format = "{timeTo}\nCapacity: {capacity}%\nPower: {power}W";
    };
  };
in
{
  options.features.desktop.waybar.enable = lib.mkEnableOption "waybar config";

  config = lib.mkIf cfg.enable {
    programs.waybar = {
      enable = true;
      systemd = {
        enable = true;
        targets = [ "hyprland-session.target" ];
      };
      style = ''
        @define-color background #1a1b26;
        @define-color background-alt #24283b;
        @define-color foreground #c0caf5;
        @define-color comment #565f89;
        @define-color cyan #7dcfff;
        @define-color green #9ece6a;
        @define-color orange #ff9e64;
        @define-color pink #bb9af7;
        @define-color purple #9d7cd8;
        @define-color red #f7768e;
        @define-color yellow #e0af68;
        @define-color blue #7aa2f7;

        * {
            border: none;
            border-radius: 0;
            font-family: "JetBrainsMono Nerd Font", "Font Awesome 6 Free", "FiraCode Nerd Font";
            font-weight: bold;
            font-size: 14px;
            min-height: 0;
        }

        window#waybar {
            background: transparent;
            color: @foreground;
        }

        tooltip {
            background: @background;
            border-radius: 10px;
            border: 2px solid @blue;
        }

        tooltip label {
            color: @foreground;
        }

        #workspaces button {
            padding: 5px 10px;
            color: @comment;
            margin-right: 5px;
            background: @background;
            border-radius: 10px;
        }

        #workspaces button.active {
            color: @background;
            background: @blue;
        }

        #workspaces button.focused {
            color: @background;
            background: @pink;
        }

        #workspaces button.urgent {
            color: @background;
            background: @red;
        }

        #workspaces button:hover {
            background: @background-alt;
            color: @foreground;
        }

        #language,
        #custom-weather,
        #custom-aibar,
        #mpris,
        #clock,
        #battery,
        #pulseaudio,
        #network,
        #cpu,
        #memory,
        #temperature,
        #disk,
        #workspaces,
        #tray,
        #backlight {
            background: @background;
            padding: 0px 10px;
            margin: 3px 0px;
            margin-top: 10px;
            border: 1px solid @background-alt;
        }

        #tray {
            border-radius: 10px;
            margin-right: 15px;
        }

        #workspaces {
            background: @background;
            border-radius: 10px;
            margin-left: 10px;
            padding-right: 0px;
            padding-left: 5px;
        }


        #clock {
            color: @orange;
            border-radius: 10px;
        }

        #custom-weather {
            color: @cyan;
            border-radius: 10px;
            margin-left: 10px;
        }

        #custom-aibar {
            color: @purple;
            border-radius: 10px;
            margin-left: 10px;
            margin-right: 5px;
        }

        #cpu {
            color: @green;
            border-radius: 10px 0px 0px 10px;
            border-right: 0px;
        }

        #memory {
            color: @cyan;
            border-left: 0px;
            border-right: 0px;
        }

        #temperature {
            color: @orange;
            border-left: 0px;
            border-right: 0px;
        }

        #disk {
            color: @purple;
            border-radius: 0px 10px 10px 0px;
            border-left: 0px;
            margin-right: 10px;
        }

        #backlight {
            color: @yellow;
            border-radius: 10px 0px 0px 10px;
            border-right: 0px;
        }

        #pulseaudio {
            color: @blue;
            border-left: 0px;
            border-right: 0px;
        }

        #pulseaudio.muted {
            color: @comment;
        }

        #network {
            color: @green;
            border-left: 0px;
            border-right: 0px;
        }

        #network.disconnected {
            color: @red;
        }

        #battery {
            color: @green;
            border-radius: 0 10px 10px 0;
            margin-right: 10px;
            border-left: 0px;
        }

        #battery.warning:not(.charging) {
            color: @yellow;
        }

        #battery.critical:not(.charging) {
            color: @red;
            animation-name: blink;
            animation-duration: 0.5s;
            animation-timing-function: linear;
            animation-iteration-count: infinite;
            animation-direction: alternate;
        }

        #language {
            color: @pink;
            border-radius: 10px;
            margin-right: 5px;
        }

        #mpris {
            color: @green;
            border-radius: 10px;
            margin-left: 10px;
        }

        #mpris.paused {
            color: @comment;
        }

        window#waybar:not(.main) #workspaces button {
            padding: 5px 7px;
            margin-right: 3px;
        }

        window#waybar:not(.main) * {
            font-size: 13px;
        }

        window#waybar:not(.main) .module {
            padding: 0px 7px;
        }

        window#waybar:not(.main) #mpris,
        window#waybar:not(.main) #language,
        window#waybar:not(.main) #custom-weather {
            margin-left: 5px;
            margin-right: 0px;
        }

        window#waybar:not(.main) #custom-aibar {
            margin-left: 5px;
        }

        window#waybar:not(.main) #temperature {
            border-radius: 0px 10px 10px 0px;
            border-right: 1px solid @background-alt;
            margin-right: 10px;
        }

        window#waybar.portrait * {
            font-size: 12px;
        }

        @keyframes blink {
            to {
                background-color: @red;
                color: @background;
            }
        }
      '';
      settings = rec {
        mainbar =
          common
          // modules
          // {
            name = "main";
            output = dell4k;
            modules-left = [
              "custom/weather"
              "hyprland/workspaces"
              "mpris"
            ];
            modules-center = [
              "hyprland/language"
              "clock"
            ];
            modules-right = [
              "custom/aibar"
              "cpu"
              "memory"
              "temperature"
              "disk"
              "backlight"
              "pulseaudio"
              "network"
              "battery"
              "tray"
            ];
          };

        compact =
          common
          // modules
          // {
            name = "compact";
            output = [
              "!${dell4k}"
              "!${dellPortrait}"
              "*"
            ];
            modules-left = [
              "hyprland/workspaces"
              "mpris#compact"
            ];
            modules-center = [
              "clock"
            ];
            modules-right = [
              "hyprland/language"
              "custom/weather#short"
              "custom/aibar"
              "cpu"
              "memory"
              "temperature"
              "backlight#compact"
              "pulseaudio#compact"
              "network#compact"
              "battery"
              "tray"
            ];

            "hyprland/workspaces" = modules."hyprland/workspaces" // {
              format = "{name}";
            };

            "mpris#compact" = modules.mpris // {
              format = "󰝚  {title}";
              format-paused = "󰏤  {title}";
              title-len = 18;
            };

            "backlight#compact" = modules.backlight // {
              format = "{icon}";
              tooltip-format = "Brightness {percent}%";
            };

            "pulseaudio#compact" = modules.pulseaudio // {
              format = "{icon}";
              tooltip-format = "{desc}\n{volume}%";
            };

            "network#compact" = modules.network // {
              format-wifi = "{icon}";
              format-ethernet = "󰈀";
              format-icons = [
                "󰤯"
                "󰤟"
                "󰤢"
                "󰤥"
                "󰤨"
              ];
            };
          };

        portrait = compact // {
          name = "portrait";
          output = dellPortrait;
          fixed-center = false;
        };
      };
    };

    home.packages = [ pkgs.ai-usagebar ];

    xdg.configFile."ai-usagebar/config.toml".text = ''
      [anthropic]
      enabled = true

      [openai]
      enabled = false

      [zai]
      enabled = false

      [openrouter]
      enabled = false
    '';
  };
}
