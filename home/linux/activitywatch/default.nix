{ pkgs, lib, ... }:
let
  # awatcher reads a single config.toml from ~/.config/awatcher
  awatcherConfig = (pkgs.formats.toml { }).generate "awatcher-config.toml" {
    server = {
      host = "127.0.0.1";
      port = 5600;
    };
    awatcher = {
      idle-timeout-seconds = 180;
      poll-time-idle-seconds = 4;
      poll-time-window-seconds = 1;
    };
  };

  categoriesFile = ./aw-categories.json;
  categories = builtins.fromJSON (builtins.readFile categoriesFile);

  applyCategories = pkgs.writeShellApplication {
    name = "aw-apply-categories";
    runtimeInputs = with pkgs; [
      curl
      jq
    ];
    text = ''
      base="http://127.0.0.1:5600/api/0/settings"
      file="${categoriesFile}"

      for _ in $(seq 1 30); do
        curl -sf -o /dev/null "$base" && break
        sleep 1
      done

      id="$(jq -r '.id' "$file")"
      sets="$(jq -cS --arg id "$id" '[{id: $id, categories: .categories}]' "$file")"
      ids="$(jq -cS --arg id "$id" '[$id]' "$file")"
      classes="$(jq -cS '.categories' "$file")"

      put() {
        local key="$1" desired="$2" current
        current="$(curl -sS "$base/$key" | jq -cS '.' 2>/dev/null || true)"
        if [ "$current" != "$desired" ]; then
          curl -sf -X POST "$base/$key" \
            -H 'Content-Type: application/json' \
            --data-binary "$desired" >/dev/null
        fi
      }

      put category_sets "$sets"
      put active_set_ids "$ids"
      put classes "$classes"
    '';
  };
in
assert builtins.isString categories.id && builtins.isList categories.categories;
{
  # The bundled aw-watcher-window/aw-watcher-afk are X11-only, so use awatcher
  # instead. Do not enable the bundled two alongside it.
  services.activitywatch = {
    enable = true;
    package = pkgs.aw-server-rust;
    watchers.awatcher = {
      package = pkgs.awatcher;
      executable = "awatcher";
    };
  };

  systemd.user.services."activitywatch-watcher-awatcher" = {
    # awatcher is a session tool: when no Wayland/X11 compositor can be reached it
    # exits immediately with status 0.
    Unit = {
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
    Service = {
      Restart = "always";
      RestartSec = 30;
    };
  };

  xdg.configFile."awatcher/config.toml".source = awatcherConfig;

  systemd.user.services.activitywatch-categories = {
    Unit = {
      Description = "Apply declarative ActivityWatch categories";
      After = [ "activitywatch.service" ];
      Requires = [ "activitywatch.service" ];
      PartOf = [ "activitywatch.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${applyCategories}/bin/aw-apply-categories";
      RemainAfterExit = true;
    };
    Install.WantedBy = [ "activitywatch.target" ];
  };
}
