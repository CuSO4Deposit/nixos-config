{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.nightcord.deja-vu;
  deja-vu = pkgs.callPackage ../../derivations/deja-vu { };
  deja-mcp = import ../../lib/deja-mcp.nix { inherit pkgs; };
  deja-archive = import ../../lib/deja-archive.nix {
    inherit pkgs;
    archiveDir = cfg.archiveDir;
  };
in
{
  options.nightcord.deja-vu.archiveDir = lib.mkOption {
    type = lib.types.str;
    default = "/home/cuso4d/.local/share/agent-history";
    description = "Directory holding the core user/assistant conversation archive backed up by restic.";
  };

  config = {
    home-manager.users.cuso4d = {
      home.packages = [ deja-vu ];
      nightcord.opencode.dejaMcp = "${deja-mcp}/bin/deja-mcp";
      nightcord.codex.dejaMcp = "${deja-mcp}/bin/deja-mcp";
    };

    systemd.tmpfiles.rules = [
      "d ${cfg.archiveDir} 0700 cuso4d users -"
    ];

    systemd.services.deja-archive = {
      description = "Archive core agent conversation messages for restic";
      serviceConfig = {
        Type = "oneshot";
        User = "cuso4d";
        Environment = [ "HOME=/home/cuso4d" ];
        ExecStart = "${deja-archive}/bin/deja-archive";
      };
    };

    systemd.timers.deja-archive = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "23:00";
        Persistent = true;
        RandomizedDelaySec = "5min";
      };
    };
  };
}
