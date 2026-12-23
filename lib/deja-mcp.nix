{ pkgs }:
let
  deja-vu = pkgs.callPackage ../derivations/deja-vu { };
in
pkgs.writeShellScriptBin "deja-mcp" ''
  exec ${deja-vu}/bin/deja mcp "$@"
''
