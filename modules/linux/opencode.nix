{
  pkgs,
  config,
  ...
}:
let
  serper-mcp-with-key = import ../../lib/serper-mcp.nix {
    inherit pkgs;
    secretPath = config.age.secrets."serper-api-key".path;
  };
in
{
  age.secrets."serper-api-key" = {
    file = ../../secrets/serper-api-key.age;
    owner = "cuso4d";
  };

  environment.systemPackages = [ pkgs.opencode ];

  home-manager.users.cuso4d.nightcord.opencode.serperMcp = "${serper-mcp-with-key}/bin/serper-mcp";
  home-manager.users.cuso4d.nightcord.codex.serperMcp = "${serper-mcp-with-key}/bin/serper-mcp";
}
