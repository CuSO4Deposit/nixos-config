{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.nightcord.rclone-rustfs;

  remotePathArg = path: env: if env != null then "\${${env}}" else path;

  linkSetup = lib.optionalString (cfg.linkPath != null) (
    "${pkgs.coreutils}/bin/ln -sfn \"${cfg.mountPoint}/\${${cfg.linkEnv}}\" \"${cfg.linkPath}\"\n"
  );
in
{
  options.nightcord.rclone-rustfs = {
    # The S3 endpoint only resolves through the office WireGuard tunnel, so a
    # broken wg0 turns this mount into a hung FUSE endpoint that blocks every
    # reader of mountPoint. Set this to false to bring the host up without it.
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to mount the RustFS S3 bucket over rclone.";
    };
    remoteName = lib.mkOption {
      type = lib.types.str;
      default = "rustfs";
      description = "remote name in rclone.conf";
    };
    remotePath = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "bucket or prefix to mount from the remote";
    };
    remotePathEnv = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "environment variable holding the bucket or prefix to mount; overrides remotePath";
    };
    mountPoint = lib.mkOption {
      type = lib.types.str;
      default = "/mnt/rustfs";
    };
    linkPath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "symlink pointing at the bucket named by linkEnv under mountPoint";
    };
    linkEnv = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "environment variable holding the bucket name for linkPath";
    };
    waitServices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "network-online.target" ];
    };
    http = {
      enable = lib.mkEnableOption "an rclone HTTP server for one bucket of the remote";
      addr = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1:8089";
        description = "listen address (--addr), keep it on loopback and front it with a reverse proxy";
      };
      remotePath = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "bucket or prefix to serve";
      };
      remotePathEnv = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "environment variable holding the bucket or prefix to serve; overrides remotePath";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (cfg.linkPath == null) == (cfg.linkEnv == null);
        message = "nightcord.rclone-rustfs.linkPath and linkEnv must be set together";
      }
    ];

    systemd.tmpfiles.rules = [
      "d ${cfg.mountPoint} 0700 cuso4d users -"
    ];

    age.secrets."rclone.conf".file = ../../secrets/rclone.conf.age;
    age.secrets."rustfs-credentials".file = ../../secrets/rustfs-credentials.age;
    age.secrets."rustfs-buckets".file = ../../secrets/rustfs-buckets.age;

    systemd.services.rclone-rustfs-mount = {
      description = "Rclone Mount RustFS Service";
      wants = [ "network-online.target" ] ++ cfg.waitServices;
      after = [ "network-online.target" ] ++ cfg.waitServices;

      serviceConfig = {
        Type = "simple";
        EnvironmentFile = [
          config.age.secrets."rustfs-credentials".path
          config.age.secrets."rustfs-buckets".path
        ];
        ExecStartPre = "${pkgs.bash}/bin/bash -c '${pkgs.fuse}/bin/fusermount3 -uz ${cfg.mountPoint} || true'";

        ExecStart = pkgs.writeShellScript "mount-rclone" ''
          set -e
          ${linkSetup}${pkgs.rclone}/bin/rclone mount \
            ${cfg.remoteName}:${remotePathArg cfg.remotePath cfg.remotePathEnv} \
            ${cfg.mountPoint} \
            --config ${config.age.secrets."rclone.conf".path} \
            --vfs-cache-mode writes \
            --vfs-cache-max-size 1G \
            --allow-other \
            --umask 0077 \
            --buffer-size 32M
        '';

        ExecStop = "${pkgs.fuse}/bin/fusermount3 -uz ${cfg.mountPoint}";

        Restart = "on-failure";
        RestartSec = "15";
      };
      wantedBy = [ "multi-user.target" ];
    };

    systemd.services.rclone-rustfs-http = lib.mkIf cfg.http.enable {
      description = "Rclone HTTP file server for RustFS";
      wants = [ "network-online.target" ] ++ cfg.waitServices;
      after = [ "network-online.target" ] ++ cfg.waitServices;
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "simple";
        EnvironmentFile = [
          config.age.secrets."rustfs-credentials".path
          config.age.secrets."rustfs-buckets".path
        ];
        ExecStart = pkgs.writeShellScript "serve-rclone-http" ''
          ${pkgs.rclone}/bin/rclone serve http \
            ${cfg.remoteName}:${remotePathArg cfg.http.remotePath cfg.http.remotePathEnv} \
            --config ${config.age.secrets."rclone.conf".path} \
            --addr ${cfg.http.addr} \
            --read-only
        '';
        Restart = "on-failure";
        RestartSec = "15";
      };
    };
  };
}
