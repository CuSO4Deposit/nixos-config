{
  config,
  inputs,
  pkgs,
  ...
}:
let
  common = import ../../lib/common.nix;
  user = config.system.primaryUser;
in
{
  imports = [
    ../common/base.nix
    ../common/desktop.nix
  ];

  system.primaryUser = common.username;
  users.users.${common.username}.home = "/Users/${common.username}";
  home-manager.users.${common.username} = import ../../home/darwin;
  programs.nh = common.nh config.users.users.${user}.home;

  nix = {
    enable = true;
    package = pkgs.lixPackageSets.stable.lix;
    settings = common.nixSettings // {
      extra-substituters = common.nixMirrors;
    };
    gc.interval = [
      {
        Weekday = 7;
        Hour = 3;
        Minute = 15;
      }
    ];
  };

  age.identityPaths = [ "${config.users.users.${user}.home}/.ssh/id_ed25519" ];
  age.secrets."serper-api-key".mode = "0444";

  # Homebrew casks install their CLIs here
  environment.systemPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];

  environment.systemPackages = with pkgs; [
    coreutils
    git
    gnumake
    jq
    (common.nvim inputs pkgs)
  ];

  homebrew.enable = true;

  # Cask Firefox is launched via Finder/LaunchServices, so it does not inherit
  # home-manager's sessionVariables. Set MOZ_LEGACY_PROFILES in the user's
  # launchd (GUI) domain so Firefox accepts the read-only home-manager-managed
  # profiles.ini instead of repeatedly prompting to pick a profile.
  # See https://github.com/nix-community/home-manager/issues/3323
  launchd.user.agents.FirefoxEnv = {
    serviceConfig = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        "launchctl setenv MOZ_LEGACY_PROFILES 1; launchctl setenv MOZ_ALLOW_DOWNGRADE 1"
      ];
      RunAtLoad = true;
    };
  };
}
