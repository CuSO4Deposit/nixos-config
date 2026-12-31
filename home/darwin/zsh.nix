{ pkgs, ... }:
let
  common = import ../../lib/common.nix;
in
{
  programs.zsh = {
    enableCompletion = true;
    autosuggestion.enable = true;
    history = {
      size = common.zshHistorySize;
      save = common.zshHistorySize;
      ignoreSpace = true;
    };
    oh-my-zsh = common.ohMyZsh pkgs;
    initContent = common.zshInit;
  };
}
