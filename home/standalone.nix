{ config, ... }:
let
  common = import ../lib/common.nix;
in
{
  programs.nh = common.nh config.home.homeDirectory;

  xdg.configFile."nix/nix.conf".text = ''
    experimental-features = ${builtins.concatStringsSep " " common.nixFeatures}
  '';
}
