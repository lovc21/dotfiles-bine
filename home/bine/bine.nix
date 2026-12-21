{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../common
    ../features
  ];

  home.username = lib.mkDefault "bine";
  home.homeDirectory = lib.mkDefault "/home/${config.home.username}";
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  # features enable/disable here
  features.cli = {
    zsh.enable = true;
    fzf.enable = true;
    bat.enable = true;
    eza.enable = true;
    zoxide.enable = true;
    fastfetch.enable = true;
    starship.enable = true;
    ai.enable = true;
    ai.herdr.settings = {
      onboarding = false;
      # "terminal" reuses the ghostty palette, so herdr follows stylix
      theme.name = "terminal";
      theme.custom.accent = config.lib.stylix.colors.withHashtag.base0D;
      ui.sound.enabled = false;
      ui.toast.delivery = "system";
      update.version_check = false;
      experimental.pane_history = true;
      keys = {
        previous_agent = "prefix+shift+a";
        next_agent = "prefix+a";
        command = [
          {
            key = "prefix+shift+l";
            type = "popup";
            command = "lazygit";
            width = "80%";
            height = "80%";
          }
        ];
      };
    };
    direnv.enable = true;
    atuin.enable = true;
    tools.enable = true;
    yazi.enable = true;
  };

  features.git.enable = true;

  features.llms.llama-cpp = {
    enable = true;
    hfRepo = "HauhauCS/Qwen3.5-9B-Uncensored-HauhauCS-Aggressive";
    hfFile = "Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf";
    alias = "qwen3.5-9b-uncensored";
    extraArgs = [
      "--fit-target"
      "8192"
      "--no-mmproj"
      "--cache-type-k"
      "q8_0"
      "--cache-type-v"
      "q8_0"
      "--temp"
      "0.6"
      "--top-p"
      "0.95"
      "--top-k"
      "20"
      "--min-p"
      "0"
    ];
  };

  features.terminal = {
    ghostty.enable = true;
    alacritty.enable = true;
    xterm.enable = false;
    gnome-console.enable = false;
  };

  features.editor = {
    neovim.enable = true;
    vscode.enable = true;
  };

  features.desktop = {
    fonts.enable = true;
    hyprland.enable = true;
    wayland.enable = true;
    waybar.enable = true;
    hyprpaper.enable = true;
    hyprlock.enable = true;
    hypridle.enable = true;
    communication.enable = true;
  };

  features.browsers = {
    firefox.enable = true;
    chromium.enable = true;
    google-chrome.enable = true;
    brave.enable = true;
  };

  features.music = {
    spotify.enable = true;
    gnome-music.enable = true;
    decibels.enable = true;
  };

  features.devops = {
    terraform.enable = true;
    kubernetes.enable = true;
    docker.enable = true;
    devcontainers.enable = true;
    cloud.enable = true;
    hashicorp.enable = true;
    security.enable = true;
  };

  features.programming = {
    go.enable = true;
    python.enable = true;
    rust.enable = true;
    zig.enable = true;
    nodejs.enable = true;
    latex.enable = true;
  };

  features.vpn.protonvpn = {
    enable = true;
    useGui = true;
  };

  features.research = {
    xournalpp.enable = true;
  };

  features.chess.enable = true;

  features."3d-printing".bambu.enable = true;

  features.torrent-client.transmission.enable = true;

  # GTK theme and icon theme
  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # GTK settings
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
    "org/gnome/nautilus/preferences" = {
      default-sort-order = "mtime";
      default-sort-in-reverse-order = true;
    };
  };

  # random packages go here
  home.packages = with pkgs; [
    gnome-tweaks
    dconf-editor
    (pkgs.symlinkJoin {
      name = "libreoffice";
      paths = [ pkgs.libreoffice ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        for f in $out/bin/*; do
          wrapProgram "$f" --set SAL_USE_VCLPLUGIN gtk3 --set GTK_THEME adw-gtk3-dark --unset QT_STYLE_OVERRIDE
        done
      '';
    })
    (pkgs.symlinkJoin {
      name = "librepods";
      paths = [ pkgs.librepods ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = "wrapProgram $out/bin/librepods --unset QT_STYLE_OVERRIDE";
    })
  ];
}
