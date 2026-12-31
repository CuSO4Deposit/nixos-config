# Keep these imports at the same depth as platform modules to preserve home.packages order.
[
  ./firefox.nix
  ./ghostty.nix
  ./agents
  ./claude
  ./codex
  ./opencode
  (
    { osConfig, ... }:
    {
      home.stateVersion = "24.11";
      programs.home-manager.enable = true;

      xdg.configFile."nix/nix.conf".text = ''
        !include ${osConfig.age.secrets."nix-access-tokens.conf".path}
      '';
    }
  )
]
