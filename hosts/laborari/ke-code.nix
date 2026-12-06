{
  config,
  lib,
  ...
}:
let
  cfg = config.nightcord.ke-code;
in
{
  options.nightcord.ke-code = {
    enable = lib.mkEnableOption "KE Code gateway";
  };

  config = lib.mkIf cfg.enable {
    age.secrets."ke-code-nginx.conf" = {
      file = ../../secrets/ke-code-nginx.conf.age;
      owner = "nginx";
      group = "nginx";
    };
    services.nginx.appendHttpConfig = lib.mkAfter ''
      include ${config.age.secrets."ke-code-nginx.conf".path};
    '';
  };
}
