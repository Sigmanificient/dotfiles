{ pkgs, username, osConfig, spicePkgs, ... }:
{
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "macchiato";
    accent = "blue";

    nvim.enable = false;
  };

  imports = [
    ./nvim

    ./bash
    ./btop
    ./fastfetch
    ./picom
    ./dunst
    ./qtile
    ./tmux
    ./zsh

    ./betterlockscreen
    ./cursor.nix
    ./extra_files.nix
    ./flameshot.nix
    ./git.nix
    ./gtk.nix
    ./kitty.nix
  ];

  xdg.configFile."xkb/symbols/us_qwerty-fr".source =
    "${pkgs.callPackage ./../system/qwerty-fr.nix {}}"
    + "/usr/share/X11/xkb/symbols/us_qwerty-fr";
  home = {
    inherit username;
    homeDirectory = "/home/${username}";

    keyboard = null; # using custom layout

    stateVersion = "22.11";
    sessionVariables.EDITOR = "nvim";

    packages = with pkgs; [
      firefox
      figma-linux

      # settings
      arandr
      brightnessctl
      python3Packages.iwlib

      # messaging
      element-desktop
      teams-for-linux
      telegram-desktop
      vesktop

      # dev
      nix-output-monitor
      gnumake
      lazygit
      tokei
      wakatime-cli
      prismlauncher

      # misc
    ] ++ (if osConfig.services.pipewire.enable then [
      pamixer
      pavucontrol
    ] else [ ]) ++ [
      gimp
      thunar
      pass

      # utils
      peek
      ripgrep
      dconf
      zip
      unzip
    ];
  };

  manual.manpages.enable = false;
  programs = {
    dircolors.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
    };

    feh.enable = true;
    home-manager.enable = true;
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.catppuccin;
    colorScheme = "mocha";
    enabledExtensions = [
      spicePkgs.extensions.fullAppDisplay
      spicePkgs.extensions.hidePodcasts
      spicePkgs.extensions.playNext
      spicePkgs.extensions.adblock
      spicePkgs.extensions.wikify
    ];
  };
}
