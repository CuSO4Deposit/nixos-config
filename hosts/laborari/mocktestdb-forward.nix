{ config, pkgs, ... }:
let
  user = "cuso4d";
  home = config.users.users.${user}.home;
  key = "${home}/.ssh/id_ed25519_pve-mockdb";
  knownHosts = "${home}/.ssh/known_hosts";

  forward = pkgs.writeShellScript "mocktestdb-ssh-forward" ''
    set -euo pipefail
    addr=$(${pkgs.iproute2}/bin/ip -4 -o addr show dev enp4s0 scope global \
      | ${pkgs.gawk}/bin/awk '{print $4}' \
      | ${pkgs.coreutils}/bin/cut -d/ -f1 \
      | ${pkgs.coreutils}/bin/head -n1)
    [ -n "$addr" ] || { echo "enp4s0 has no global IPv4 address" >&2; exit 1; }

    exec ${pkgs.openssh}/bin/ssh -N \
      -o ControlMaster=no \
      -o ControlPath=none \
      -o ControlPersist=no \
      -o BatchMode=yes \
      -o IdentitiesOnly=yes \
      -o PreferredAuthentications=publickey \
      -o PasswordAuthentication=no \
      -o KbdInteractiveAuthentication=no \
      -o StrictHostKeyChecking=yes \
      -o UserKnownHostsFile=${knownHosts} \
      -o ExitOnForwardFailure=yes \
      -o ServerAliveInterval=30 \
      -o ServerAliveCountMax=3 \
      -o TCPKeepAlive=yes \
      -o ConnectTimeout=10 \
      -i ${key} \
      -L "$addr:22220:127.0.0.1:2223" \
      user@192.168.63.74
  '';
in
{
  networking.firewall.allowedTCPPorts = [ 22220 ];

  systemd.services.mocktestdb-ssh-forward = {
    description = "Forward mocktestdb SSH on enp4s0";
    wantedBy = [ "multi-user.target" ];
    wants = [
      "network-online.target"
      "wg-quick-wg0.service"
    ];
    after = [
      "network-online.target"
      "wg-quick-wg0.service"
    ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      User = user;
      Group = "users";
      Environment = [ "HOME=${home}" ];
      ExecStart = "${forward}";
      Restart = "always";
      RestartSec = 5;
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_NETLINK"
        "AF_INET"
        "AF_INET6"
      ];
    };
  };
}
