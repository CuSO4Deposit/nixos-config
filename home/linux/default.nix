{
  pkgs,
  agenix,
  inputs,
  nixosConfig,
  ...
}:
let
  common = import ../../lib/common.nix;
  wemeet-wayland = pkgs.callPackage ../../derivations/wemeet-wayland { inherit inputs; };
  copyq-wayland-clipboard-fix = pkgs.callPackage ../../derivations/copyq-wayland-clipboard-fix { };
in
{
  home.homeDirectory = "/home/cuso4d";
  home.username = common.username;

  xdg.configFile."nix/nix.conf".text = ''
    !include ${nixosConfig.age.secrets."nix-access-tokens.conf".path}
  '';

  home.packages = with pkgs; [
    # GUI
    evolution
    feishu
    (pkgs.callPackage ../../derivations/feishu-fcitx5 { })
    filezilla
    ghostty
    grim
    keepassxc
    localsend
    logseq
    # QQ's bundled avsdk/librtmp.so still links libnettle.so.8/libhogweed.so.6,
    # while nixpkgs defaults to nettle 4. Drop once QQ or nixpkgs ships a
    # build using nettle 4's ABI.
    (qq.overrideAttrs (old: {
      buildInputs = old.buildInputs ++ [ pkgs.nettle_3 ];
    }))
    slurp
    telegram-desktop
    vlc
    wechat
    wemeet-wayland
    wofi
    zeal
    zotero

    # utils
    wl-clipboard
  ];

  imports = [
    ./activitywatch.nix
    ./dunst.nix
    ./fcitx5.nix
    ../common/ghostty.nix
    ./hypridle.nix
    ./hyprland.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ./herdr.nix
    ../common/firefox.nix
    ../common/agents
    ../common/claude
    ../common/codex
    ../common/opencode
    ./waybar.nix
    ./wofi
    ./xdg.nix
    agenix.homeManagerModules.default
  ];

  programs.home-manager.enable = true;
  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override {
      cudaSupport = true;
    };
  };
  programs.zathura = {
    enable = true;
    mappings = {
      u = "scroll half-up";
      d = "scroll half-down";
      "<C-d>" = "toggle_page_mode";
    };
    options = {
      recolor = true;
      recolor-darkcolor = "#c0caf5";
      recolor-lightcolor = "#1a1b26";
      selection-clipboard = "clipboard";
    };
    package = pkgs.zathura.override {
      plugins = with pkgs.zathuraPkgs; [
        zathura_pdf_mupdf
      ];
    };
  };

  services.copyq = {
    enable = true;
    forceXWayland = false;
    # Remove together with derivations/copyq-wayland-clipboard-fix once
    # CopyQ includes upstream commit 73b9fe63 (after 17.0.0).
    package = copyq-wayland-clipboard-fix;
  };

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.11"; # Did you read the comment?
}
