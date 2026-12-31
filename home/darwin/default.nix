{ pkgs, ... }:
let
  common = import ../../lib/common.nix;
in
{
  imports = [
    ../../modules/common/cli.nix
    ./zsh.nix
    ./aerospace.nix
  ]
  ++ import ../common/desktop.nix
  ++ [ ../common/herdr ];

  home.sessionVariables = common.envVars;
  home.packages =
    (common.cliPackages pkgs)
    ++ (with pkgs; [
      fzf
      htop
      opencode
    ]);

  programs.git.settings = common.gitSettings;
  programs.tmux.mouse = true;
}
