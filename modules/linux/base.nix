# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  common = import ../../lib/common.nix;
  laborariKey = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVArC4/HDAClsRY1JZBWpfKDXvln2nxoL09RSwMm4Bs8X2SxE4UUyvqnl6idBg6d5LcIC9ftdwhRJvLDGKLxAm2tcEE+wngHj5lKIAzmOTMJRUSWj25U8q/F6sBaEYrGKOUyxKJGpv9mTTfjHfO7Ykf1nudZShZP1/oZnRWq1jmIXUwUAHFndDjIwujhF2w47LchbVRVaZHf3mNY+CTXL0N3dQzexxz15zMi9F3ErsRXbG64K6PSGhts+ieCEguFo07eCylFtOHqP4eeCxEWl9mHUsUwDgz3a0oGSGZzc3Ip8t3KHj3ypihpIUQR8RiYTfVEcUK6JGlqHm0vg/0Q1Va9vdyvoxlIM7n+AUpJc1OfkvBrocDbpYCOiJZu+59zXwHwSVC6IukE1dcvLtgNKb8RNnzYWWRx7PRDOkjAc/XELjnYgVianjwe9KGtL2s1p2rZraeod3y6COHISOtsNgk24hlz/PM0m8y41ABy+61BCNUEYTpI8F3RAIib/FuYw33i+8ZG6EhRmlLjm8K8MDocjgOhiUptW6spvcM23eiGb0TEfbdH1kiTjnb62KRS/OPZBuGmOBCb3hyki53MQ29UsJ49N2DLqt2QPnS3SYWbFXISrzKe2EKdkl9R8XCyzZ+CiPCEo7XTNwaK3pgFb8hcYbIfKi14KfoclXLt7Yjp9TyxAbHgtWFU0eUTgxBDSFaglpKmEXssB4OAtwS0/nR/8I5vI8kPZ4uyBdX5RM+DFTDTsKBZFKu3aCLsp7kzUou022hFyxhWhNH9dyPiciFdsYL8d69AMHaUdm2kXdcO1ZvAlrYh4lAsK54Hbr9HHokZeIZs5KXGRwYcC+0KK1WP7cuY9cB/2DLjB4kr6WNmD5irRff9MeQbbv5N+aHy20VrN/ZUF8HcZD3NpZMz2yU96x6GBq7Ju2M9PrTFqzoYttlIBDyWFZo44bldrePinUkbXRucqWVZpaEXadT1LEe6/YVr8/XlUeZK8s/JS8MLGBLvQwkRcswjTrLiuXhDg3CPR3TemNrPzCZj4wCq4eWkwpTIQx389n4cb5rZ+fVHdSAtrGcd6TjGvoykHQLHoRfyFOeish0P91I5mLE6V6lE69Yu/RXQlQE4o5Ucml/U0WGUVWmsYdRD8MhSN4XGXVGjRwVI6l1KTHsx5MUa4j8fSxna4J5HC+DHAlQgffm6y3VyiaFBoZI0wN70Aev51OTVgSknTmSTzzl6RMbIG6zR/S+L3eLJerOuoAsYTnObLJ9/iXuDkJ4JL/A/QciYY4unQgKcmBMUfHkD6azeLMUX8NYPUOUUOVb2UYa6FvcMygInoOYI4s2l0XfvrM4E91XkU1gvuTIZ9/Lcb4pEd0XuFKGYkv/CV8oKhi2DHtbX2RHgdVSe2yVGupm81LFPwFdbe/YRrQbab00UEd1/rAWtBE246Eq3/efJaeSR68tKkacow+dCL281mdQ++3GdSn5bQaVxbLfGw1JBLMwe+ZnO7OWh8e5AMljVZpgB9xyCcWLz5OjOznKnDsgXXYfKQvWs2RBXUNHyL0QizLmRYc4gKHzZDBwPdjcRHIarYRVkqklK2wQAH8yFi2YELwwHKRUL6arjqOEPOisi2VGO6uG0jyJD0faf6bUAeaJ7jSeCbYiy9TnWIexdNrpi2XiKaUrV+hskGfCg9f9YlmF9G3BNRv1iiMIKeIFtWrdiNCuxEaXEBjlRbme/qmPVWlCYJESvpaQVH34g9FRvk6yffShZgkLgOHTKmEs3D+GyHxAkmhLxLiU6GYPZOq43KGecmOv cuso4d@nightcord-laborari";
in
{
  imports = [
    ./internal-cache.nix
  ];

  age.identityPaths = lib.map (x: "/home/${x}/.ssh/id_ed25519") (
    lib.attrNames (lib.attrsets.filterAttrs (_: v: v.isNormalUser) config.users.users)
  );

  environment.systemPackages =
    (common.cliPackages pkgs)
    ++ (with pkgs; [
      at
      busybox
      git
      jq
      (common.nvim inputs pkgs)
    ]);

  environment.variables = common.envVars;

  age.secrets."nix-access-tokens.conf" = {
    file = ../../secrets/nix-access-tokens.conf.age;
    owner = common.username;
  };

  age.secrets."nixvim-minuet-deepseek-api-key" = {
    file = ../../secrets/nixvim-minuet-deepseek-api-key.age;
    mode = "0444";
  };

  age.secrets."deepseek-api-key" = {
    file = ../../secrets/deepseek-api-key.age;
    mode = "0444";
  };

  environment.etc."zshenv.local".text = ''
    secret_path=${config.age.secrets."nixvim-minuet-deepseek-api-key".path}
    if [ -r "$secret_path" ]; then
      export NIXVIM_MINUET_DEEPSEEK_API_KEY="$(cat "$secret_path")"
    fi
    deepseek_key_path=${config.age.secrets."deepseek-api-key".path}
    if [ -r "$deepseek_key_path" ]; then
      export DEEPSEEK_API_KEY="$(cat "$deepseek_key_path")"
    fi
  '';
  environment.etc."profile.local".text = ''
    secret_path=${config.age.secrets."nixvim-minuet-deepseek-api-key".path}
    if [ -r "$secret_path" ]; then
      export NIXVIM_MINUET_DEEPSEEK_API_KEY="$(cat "$secret_path")"
    fi
    deepseek_key_path=${config.age.secrets."deepseek-api-key".path}
    if [ -r "$deepseek_key_path" ]; then
      export DEEPSEEK_API_KEY="$(cat "$deepseek_key_path")"
    fi
  '';

  networking.resolvconf.enable = !(config.services.resolved.enable);

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.optimise.automatic = true;
  nix.settings.auto-optimise-store = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # https://github.com/NixOS/nixpkgs/issues/158356#issuecomment-1556882689
  nix.settings.substituters = lib.mkForce [
    "https://mirrors.ustc.edu.cn/nix-channels/store"
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
  ];
  # extra-substituters / extra-trusted-public-keys for the internal cache live
  # in modules/linux/internal-cache.nix so a host can opt out of it.
  nix.settings.trusted-users = [
    "cuso4d"
    "root"
  ];

  nixpkgs.config.allowUnfree = true;

  # OOM configuration: prevent nix-daemon from freezing the system
  # https://discourse.nixos.org/t/nix-build-ate-my-ram/35752
  systemd = {
    slices."nix-daemon".sliceConfig = {
      ManagedOOMMemoryPressure = "kill";
      ManagedOOMMemoryPressureLimit = "50%";
    };
    services."nix-daemon".serviceConfig = {
      Slice = "nix-daemon.slice";
      OOMScoreAdjust = 1000;
      CPUWeight = 50;
    };
  };

  services.atd.enable = true;
  services.openssh = {
    enable = true;
    settings.KbdInteractiveAuthentication = false;
    settings.PasswordAuthentication = false;
    settings.PermitRootLogin = "no";
  };
  services.resolved = {
    enable = true;
  };
  services.journald.settings.Journal.SystemMaxUse = "1G";

  users.users.cuso4d = {
    isNormalUser = true;
    home = "/home/cuso4d";
    # 0700 would zero the POSIX ACL mask on /home/cuso4d (the group-class
    # bits ARE the mask), silently dropping the u:syncthing:--x traverse
    # entry set via tmpfiles and breaking Syncthing. 0710 keeps mask=--x so
    # syncthing can traverse into ~/syncthing; other stays --- for privacy.
    homeMode = "710";
    extraGroups = [
      "docker"
      "wheel"
      "networkmanager"
    ];
    linger = true;
    openssh.authorizedKeys.keys = [
      laborariKey
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMJD6JpxiKFEThom4/HMchI8S08+Tuxvp04xSLxtMMLH cuso4d"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEgnoIeHJv3VVT9SgOELc0rlnPz+cv4uA2yESbLdJ7Vv cuso4d"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAuc62mBhz6WsjQ8A18hy4LhtmZpBtj/6vMsAUF0/gm cuso4d"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAzaVljG6lJvVE4u5h9p76FIgWm4HQuWjdBPD7P1bQ+t cuso4d"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF4rWlDqIGqCRsXaF/QuYuMrWIvQ1fFLr8XyxCFQl07q cuso4d@nightcord-lexikos"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJS3aK2ZMI10D0zQaLXzWXwxbWAUqvO55IYCBoAYFz1 cuso4d@nightcord-dynamica"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEVOjjy6t6+Eo5CoGRAUM6VSO1Npik9E0UsOXIVMl90E cuso4d@nightcord-proximo"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE2iNJhvz4sWKAi1p8Y1VYjw7cORp1rMryDQRPO8lYOj cuso4d@nightcord-redivia"
    ];
  };

  users.defaultUserShell = pkgs.zsh;

  programs.nh = {
    enable = true;
    flake = "${config.users.users.${common.username}.home}/.nixos";
  };

  programs.direnv = {
    enable = true;
    loadInNixShell = true;
    nix-direnv = {
      enable = true;
      package = pkgs.nix-direnv;
    };
  };

  programs.git = {
    config = common.gitSettings;
    enable = true;
    lfs.enable = true;
  };

  programs.htop = {
    enable = true;
    settings = {
      hide_kernel_threads = true;
      hide_userland_threads = true;
      highlight_base_name = true;
      highlight_megabytes = true;
      show_program_path = false;
      tree_view = false;
    };
  };

  programs.tmux = {
    clock24 = true;
    enable = true;
    extraConfig = ''
      set -g mouse on
      set -s extended-keys on
      set -as terminal-features ',xterm*:extkeys'
    '';
    keyMode = "vi";
    plugins = with pkgs.tmuxPlugins; [
      tokyo-night-tmux
    ];
  };

  programs.zsh = {
    autosuggestions.enable = true;
    enable = true;
    histSize = 50000;

    interactiveShellInit = common.zshInit;

    ohMyZsh = {
      enable = true;
      package = pkgs.callPackage ../../derivations/oh-cus-zsh { };
      inherit (common.ohMyZsh) plugins theme;
    };

    shellAliases = common.shellAliases;
    syntaxHighlighting.enable = true;
  };

  virtualisation.docker.enable = true;
}
