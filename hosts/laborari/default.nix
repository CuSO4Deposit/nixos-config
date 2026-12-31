{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/linux/desktop.nix
    ../../modules/linux/internal-dns.nix
    ../../modules/linux/rustfs-mount.nix
    ../../modules/linux/rclone-webdav-mount.nix
    ../../modules/linux/restic-backup.nix
    ../../modules/linux/attic-cache.nix
    ../../modules/linux/nix-auto-build
    ../../modules/linux/office-wg.nix
    ../../modules/linux/server.nix
    ../../modules/linux/archive.nix
    ../../modules/linux/archive-firefox.nix
    ../../modules/linux/deja-vu.nix
    ../../modules/linux/syncthing.nix
    ../hardware-configuration/laborari.nix
    ./ke-code.nix
    ./nginx.nix
    ./mocktestdb-forward.nix
    ./terraria.nix
    ./terraria2.nix
    ./observable.nix
    ./hermes
    ./mautrix-telegram.nix
    ./restic.nix
    ./wastebin.nix
    ./vita-grid.nix
  ];

  services.terraria.enable = false;
  nightcord.terraria2.enable = false;

  systemd.timers.fstrim.timerConfig = {
    OnCalendar = lib.mkForce [ "Sun *-*-* 21:00:00" ];
    RandomizedDelaySec = lib.mkForce "0";
    Persistent = lib.mkForce false;
  };

  systemd.services.fstrim.serviceConfig.ExecCondition =
    map (unit: "!${config.systemd.package}/bin/systemctl --quiet is-active ${unit}")
      [
        "nix-auto-build.service"
        "nix-auto-build-gc.service"
        "nix-gc.service"
        "nix-optimise.service"
        "archive-firefox.service"
        "restic-backups-laborari.service"
        "restic-restore-test-laborari.service"
      ];

  nightcord.internal-dns = {
    enable = true;
    hostOverrides = {
      "10.20.0.2" = [
        config.nightcord.attic-cache.hostName
        "nix-auto-build.internal"
      ];
    };
    laborariAddress = "127.0.0.1";
    proximoAddress = "10.20.0.1";
  };

  nightcord.ke-code.enable = true;

  nightcord.syncthing.deviceName = "nightcord-laborari";

  age.secrets = {
    "office-band.conf".file = ../../secrets/office-band.conf.age;
    "wg-laborari.conf".file = ../../secrets/wg-laborari.conf.age;
    "nix-cache-signing-key".file = ../../secrets/nix-cache-signing-key.age;
    "attic-env".file = ../../secrets/attic-env.age;
    "attic-token".file = ../../secrets/attic-token.age;
    "piwigo-nginx.conf" = {
      file = ../../secrets/piwigo-nginx.conf.age;
      owner = "nginx";
      group = "nginx";
    };
    "cloudflare-origin-cert.pem" = {
      file = ../../secrets/cloudflare-origin-cert.pem.age;
      owner = "nginx";
      group = "nginx";
    };
    "cloudflare-origin-key.pem" = {
      file = ../../secrets/cloudflare-origin-key.pem.age;
      owner = "nginx";
      group = "nginx";
    };
    "file-nginx.conf" = {
      file = ../../secrets/file-nginx.conf.age;
      owner = "nginx";
      group = "nginx";
    };
    "file-htpasswd" = {
      file = ../../secrets/file-htpasswd.age;
      owner = "nginx";
      group = "nginx";
    };
  };

  boot.binfmt.emulatedSystems = [
    "loongarch64-linux"
  ];

  nightcord.nix-auto-build = {
    enable = true;
    cachePath = "/mnt/rustfs-cache";
    cachePublicKey = "nix-cache.laborari:wPKpQRXxNF7jBk6A1vn26ObhXAEWN8jF0QCTkdT+qe0=";
    pushCache = "nightcord";
    pushEndpoint = "http://${config.nightcord.attic-cache.hostName}/";
    pushTokenFile = config.age.secrets."attic-token".path;
  };

  nightcord.attic-cache = {
    enable = true;
    bucketEnv = "RUSTFS_ATTIC_BUCKET";
    s3Upstream = "https://oss.kclab.cloud";
    s3Host = "oss.kclab.cloud";
    environmentFile = config.age.secrets."attic-env".path;
    extraEnvironmentFiles = [
      config.age.secrets."rustfs-credentials".path
      config.age.secrets."rustfs-buckets".path
    ];
  };

  systemd.services.nix-auto-build = {
    wants = [
      "atticd.service"
      "nginx.service"
    ];
    after = [
      "atticd.service"
      "nginx.service"
    ];
  };

  nightcord.proxy = "http://127.0.0.1:20172";
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv4.conf.all.forwarding" = 1;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.enable = true;

  # OBS comes from home-manager, so the virtual camera module is set up here.
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=1 card_label="OBS Virtual Camera" exclusive_caps=1
  '';

  # OpenGL
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
  };
  home-manager.users.cuso4d = {
    imports = [ ./home.nix ];
  };

  nightcord.rclone-rustfs.waitServices = [
    "wg-quick-wg0.service"
  ];

  nightcord.rclone-rustfs.linkPath = "/mnt/rustfs-cache";
  nightcord.rclone-rustfs.linkEnv = "RUSTFS_NIX_CACHE_BUCKET";

  nightcord.rclone-rustfs.http = {
    enable = true;
    remotePathEnv = "RUSTFS_FILE_BUCKET";
  };

  nightcord.rclone-webdav = {
    enable = true;
    remotePath = "/webdav";
  };

  networking.firewall.allowedTCPPorts = [
    22222
    2053
    8080
    25598
    25599
  ];
  networking.firewall.allowedUDPPorts = [ 5182 ];
  networking.firewall.trustedInterfaces = [ "wg2" ];
  networking.hostName = "nightcord-laborari";
  # Keep NetworkManager from changing the kernel's IPv4 forwarding state.
  networking.networkmanager.settings.connection."ipv4.forwarding" = 3;
  networking.nat = {
    enable = true;
    internalInterfaces = [ "wg2" ];
    externalInterface = "enp4s0";
  };
  networking.networkmanager.enable = true;
  networking.proxy.httpProxy = config.nightcord.proxy;
  networking.proxy.httpsProxy = config.nightcord.proxy;
  networking.proxy.noProxy = "127.0.0.1,localhost,.internal,mirrors.ustc.edu.cn,mirrors.tuna.tsinghua.edu.cn,api.deepseek.com";
  networking.wg-quick.interfaces.wg1.configFile = config.age.secrets."office-band.conf".path;
  networking.wg-quick.interfaces.wg2.configFile = config.age.secrets."wg-laborari.conf".path;

  # wg-quick's configFile mode leaves the interface behind if ExecStop fails
  # (e.g. /tmp with the generated config got cleaned), so the next start aborts
  # with "<if> already exists". Delete any leftover interface before starting.
  systemd.services."wg-quick-wg1".serviceConfig.ExecStartPre = [
    "-${pkgs.iproute2}/bin/ip link del wg1"
  ];
  systemd.services."wg-quick-wg2".serviceConfig.ExecStartPre = [
    "-${pkgs.iproute2}/bin/ip link del wg2"
  ];

  environment.systemPackages = with pkgs; [
    hmcl
  ];

  programs.mosh.enable = true;
  programs.steam.enable = true;

  services.openssh.ports = [ 22222 ];
  services.xserver.videoDrivers = [ "nvidia" ];
  services.v2raya.enable = true;

  time.timeZone = "Etc/UTC";

  users.users."guest" = {
    isNormalUser = true;
    home = "/home/guest";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOIEu5dDs5aj4vo5cG7BFiGCDPAyQ6VEnijrO1X2m34v"
    ];
  };

  systemd.tmpfiles.rules = [
    "d /home/guest 0700 guest users 10d"
  ];

  virtualisation.docker = {
    daemon.settings = {
      proxies = {
        http-proxy = config.nightcord.proxy;
        https-proxy = config.nightcord.proxy;
      };
      registry-mirrors = [
        "https://docker-0.unsee.tech"
        "https://docker.mirrors.kclab.cloud/"
        "https://docker.1panel.live"
      ];
    };
    enable = true;
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
