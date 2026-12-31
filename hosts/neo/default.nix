let
  proxy = "http://127.0.0.1:7890";
  proxyEnv = {
    http_proxy = proxy;
    https_proxy = proxy;
    all_proxy = "socks5://127.0.0.1:7890";
    no_proxy = "127.0.0.1,localhost,::1,.local,10.20.0.0/24,192.168.31.0/24";
  };
in
{
  system.stateVersion = 6;
  time.timeZone = "GMT";

  networking.hostName = "nightcord-neo";

  nix.envVars = proxyEnv;

  security.sudo.extraConfig = ''
    Defaults env_keep += "http_proxy https_proxy all_proxy no_proxy"
  '';

  # GUI apps come from Homebrew casks
  homebrew = {
    casks = [
      "nikitabobko/tap/aerospace"
      "ghostty"
      "firefox"
      "logseq-og"
      "clash-verge-rev"
      "keepassxc"
      "localsend"
      "steam"
      "telegram"
      "vlc"
      "zotero"
      "feishu"
      "wechat"
      "qq"
      "tencent-meeting"
    ];
    onActivation.extraEnv = proxyEnv;
  };

  system.defaults = {
    dock.autohide = true;
    finder.AppleShowAllExtensions = true;
    finder.FXPreferredViewStyle = "Nlsv";
    finder.ShowPathbar = true;
  };
}
