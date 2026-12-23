{ pkgs, archiveDir }:
let
  deja-vu = pkgs.callPackage ../derivations/deja-vu { };
  inherit (pkgs) lib;
in
pkgs.writeShellApplication {
  name = "deja-archive";
  runtimeInputs = [
    deja-vu
    pkgs.coreutils
    pkgs.findutils
    pkgs.jq
  ];
  text = ''
    umask 077

    archive_dir=${lib.escapeShellArg archiveDir}
    mkdir -p "$archive_dir"
    work=$(mktemp -d)
    out=$(mktemp "$archive_dir/.core.jsonl.XXXXXX")
    trap 'rm -rf "$work" "$out"' EXIT

    deja index --quiet --allow-partial
    mkdir -p "$work/export"
    deja sync export "$work/export" --full --defer-watermark --peer backup

    find "$work/export" -maxdepth 1 -type f -name 'deja-sync-*.jsonl' -exec cat {} + \
      | jq -c -S 'select((.role == "user" or .role == "assistant") and .harness != "deja")' \
      | LC_ALL=C sort > "$out"

    if [ ! -s "$out" ]; then
      echo "deja-archive: no user/assistant records found" >&2
      exit 1
    fi

    mv -f "$out" "$archive_dir/core.jsonl"
    printf 'deja-archive: %s records, %s bytes\n' \
      "$(wc -l < "$archive_dir/core.jsonl")" \
      "$(stat -c %s "$archive_dir/core.jsonl")"
  '';
}
