{ pkgs, ... }: {
  imports = [
    ./fonts.nix
    ./hyprland.nix
    ./wayland.nix
    ./waybar.nix
    ./hyprpaper.nix
    ./hyprlock.nix
    ./hypridle.nix
    ./stylix-overrides.nix
    ./communication.nix
  ];

  home.packages = with pkgs; [
  ];
}
