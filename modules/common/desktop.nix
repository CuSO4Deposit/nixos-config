{ config, pkgs, ... }:
let
  common = import ../../lib/common.nix;
  serperMcp = import ../../lib/serper-mcp.nix {
    inherit pkgs;
    secretPath = config.age.secrets."serper-api-key".path;
  };
in
{
  fonts.packages = common.fonts pkgs;
  age.secrets."serper-api-key".file = ../../secrets/serper-api-key.age;

  home-manager = {
    backupFileExtension = "backup";
    overwriteBackup = true;
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${common.username}.nightcord = {
      opencode.serperMcp = "${serperMcp}/bin/serper-mcp";
      codex.serperMcp = "${serperMcp}/bin/serper-mcp";
    };
  };
}
