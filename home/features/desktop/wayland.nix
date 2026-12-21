{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.features.desktop.wayland;
in
{
  options.features.desktop.wayland.enable = lib.mkEnableOption "wayland extra tools and config";

  config = lib.mkIf cfg.enable {
    programs.wofi = {
      enable = true;
      settings = {
        width = 600;
        height = 400;
        location = "center";
        show = "drun";
        prompt = "Search...";
        filter_rate = 100;
        allow_markup = true;
        no_actions = true;
        halign = "fill";
        orientation = "vertical";
        content_halign = "fill";
        insensitive = true;
        allow_images = true;
        image_size = 32;
        gtk_dark = true;
      };
    };

    home.packages = with pkgs; [
      grim
      slurp
      wf-recorder
      wl-mirror
      wl-clipboard
      clipman
      wlogout
      waypipe
      wtype
      ydotool
      dunst
      libnotify
      qt6.qtwayland
      qt5.qtwayland
      pavucontrol
      networkmanagerapplet
      networkmanager_dmenu
      nautilus
    ];

    services.dunst = {
      enable = true;
      settings = {
        global = {
          width = 300;
          height = 100;
          offset = "30x50";
          origin = "top-right";
          transparency = 10;
          corner_radius = 10;
          timeout = 5;
        };
        urgency_low.timeout = 3;
        urgency_normal.timeout = 5;
        urgency_critical.timeout = 0;
      };
    };

    xdg.configFile."networkmanager-dmenu/config.ini".text = ''
      [dmenu]
      dmenu_command = wofi --dmenu --prompt "Wi-Fi"
    '';
  };
}
