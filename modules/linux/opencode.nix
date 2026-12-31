{ pkgs, ... }:
let
  common = import ../../lib/common.nix;
in
{
  age.secrets."serper-api-key".owner = common.username;
  environment.systemPackages = [ pkgs.opencode ];
}
