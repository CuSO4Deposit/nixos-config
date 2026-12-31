{
  pkgs,
  agenix,
  inputs,
  ...
}:
let
  wemeet-wayland = pkgs.callPackage ../../derivations/wemeet-wayland { inherit inputs; };
  copyq-wayland-clipboard-fix = pkgs.callPackage ../../derivations/copyq-wayland-clipboard-fix { };
in
{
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
    obs-studio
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
    ./activitywatch
    ./dunst.nix
    ./fcitx5.nix
    ./hypridle.nix
    ./hyprland.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ./herdr.nix
  ]
  ++ import ../common/desktop.nix
  ++ [
    ./waybar.nix
    ./wofi
    ./xdg.nix
    agenix.homeManagerModules.default
  ];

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
}
