let
  proximo-host = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBnPi9CTg8uMgIFCr/sQxo8Fmn/wuJioDnb8SiVk7GUw";
  proximo-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEVOjjy6t6+Eo5CoGRAUM6VSO1Npik9E0UsOXIVMl90E";
  dynamica-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL/tpmLxVSyNLRsaUZmCaUC5uPmFhWl17fITU4LAKj+F";
  laborari-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAzaVljG6lJvVE4u5h9p76FIgWm4HQuWjdBPD7P1bQ+t";
  lexikos-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEqYxALoBtJ9fo0zLZComsvnfUgMtqnAMa12TaDUaIjA";
  racknerd-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPnYFpz87BawPKMFemAMSrGk63McwE1Xn1CPUIyfhiQS CuSO4D@racknerd-87f185";
  neo-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBJsl7icwCNTxnCpRkwgP6eTaOHBOqp5fa/G7dak8RI9 cuso4d@cuso4ds-MacBook-Neo.local";
  hosts = [
    proximo-host
  ];
  users = [
    dynamica-user
    laborari-user
    proximo-user
    lexikos-user
    neo-user
  ];
  all = hosts ++ users;

  # Host-specific key groups
  proximo = [
    proximo-host
    proximo-user
  ];
  laborari = [ laborari-user ];
  lexikos = [ lexikos-user ];
  dynamica = [ dynamica-user ];
  racknerd = [ racknerd-user ];
  desktops = [
    dynamica-user
    laborari-user
    lexikos-user
    neo-user
  ];
in
{
  # proximo only
  "ghorg-github-token.age".publicKeys = proximo;
  "ghorg-github-token-sayori.age".publicKeys = proximo;
  "ghorg-work-0.yaml.age".publicKeys = proximo;
  "wg-proximo.conf.age".publicKeys = proximo;
  "observable-cuso4d-env.age".publicKeys = proximo;
  "piwigo-db-password.age".publicKeys = proximo ++ laborari;

  # laborari only
  "cloudflare-origin-cert.pem.age".publicKeys = laborari;
  "cloudflare-origin-key.pem.age".publicKeys = laborari;
  "file-htpasswd.age".publicKeys = laborari;
  "file-nginx.conf.age".publicKeys = laborari;
  "mautrix-telegram-nginx.conf.age".publicKeys = laborari;
  "nix-cache-signing-key.age".publicKeys = laborari;
  "attic-env.age".publicKeys = laborari;
  "attic-token.age".publicKeys = laborari;
  "rustfs-credentials.age".publicKeys = laborari;
  "rustfs-buckets.age".publicKeys = laborari;
  "piwigo-nginx.conf.age".publicKeys = laborari;
  "wg-laborari.conf.age".publicKeys = laborari;
  "observable-htpasswd.age".publicKeys = laborari;
  "observable-nginx.conf.age".publicKeys = laborari;
  "hermes-env.age".publicKeys = laborari;
  "sayori-git-token.age".publicKeys = laborari;
  "wastebin.env.age".publicKeys = laborari;
  "wastebin-nginx.conf.age".publicKeys = laborari;
  "wastebin-url.age".publicKeys = laborari;
  "wastebin-auth.age".publicKeys = laborari;
  "wastebin.htpasswd.age".publicKeys = laborari;
  "ke-code-nginx.conf.age".publicKeys = laborari;

  # lexikos only
  "wg-lexikos.conf.age".publicKeys = lexikos;

  # shared across multiple hosts
  "office.conf.age".publicKeys = dynamica ++ laborari ++ lexikos;
  "office-band.conf.age".publicKeys = laborari ++ lexikos;
  "office-vpn.ovpn.age".publicKeys = all;
  "office-vpn.auth.age".publicKeys = all;
  "nix-access-tokens.conf.age".publicKeys = all;
  "rclone.conf.age".publicKeys = proximo ++ laborari ++ lexikos ++ racknerd;
  "restic-password.age".publicKeys = proximo ++ laborari ++ lexikos ++ racknerd;
  "ntfy-topic.age".publicKeys = proximo ++ laborari ++ lexikos ++ racknerd;

  "nixvim-minuet-deepseek-api-key.age".publicKeys = all;
  "deepseek-api-key.age".publicKeys = all;

  # openclaw / desktop hosts
  "openclaw-env.age".publicKeys = desktops;
  "nowplaying-url.age".publicKeys = desktops;
  "serper-api-key.age".publicKeys = desktops;
  "telegram-bot-token.age".publicKeys = desktops;
  "telegram-bot-token-yoshino.age".publicKeys = desktops;
  "telegram-bot-token-yuuka.age".publicKeys = desktops;
  "zotero-api-key.age".publicKeys = desktops;
  "zotero-user-id.age".publicKeys = desktops;
}
