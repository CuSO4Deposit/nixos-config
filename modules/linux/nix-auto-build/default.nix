{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.nightcord.nix-auto-build;

  dashboardHtml = ./dashboard.html;

  buildScript = pkgs.writeShellScript "nix-auto-build" ''
    set -euo pipefail

    REPO="${cfg.repoPath}"
    STATUS_DIR="${cfg.statusDir}"
    HOSTS="${lib.concatStringsSep " " cfg.hosts}"
    MIRROR_REPO="$STATUS_DIR/repo.git"
    WORKTREE="$STATUS_DIR/worktree"
    FAILED=0

    export XDG_CONFIG_HOME="$STATUS_DIR/xdg"
    mkdir -p "$STATUS_DIR" "$XDG_CONFIG_HOME/attic"
    cat > "$XDG_CONFIG_HOME/attic/config.toml" <<EOF
    [servers.laborari]
    endpoint = "${cfg.pushEndpoint}"
    token-file = "$CREDENTIALS_DIRECTORY/attic-token"
    EOF
    chmod 600 "$XDG_CONFIG_HOME/attic/config.toml"

    # Load existing history or start fresh
    if [ -f "$STATUS_DIR/status.json" ]; then
      PREV_HISTORY=$(jq -c '.history // []' "$STATUS_DIR/status.json")
    else
      PREV_HISTORY="[]"
    fi

    # Initialize status.json preserving history
    now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    jq -n --arg t "$now" --argjson hist "$PREV_HISTORY" \
      '{last_run: $t, hosts: {}, history: $hist}' > "$STATUS_DIR/status.json"

    update_status() {
      local host="$1" status="$2" extra="''${3:-}"
      local ts
      ts=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
      local expr=".hosts[\"$host\"].status = \"$status\" | .hosts[\"$host\"].updated = \"$ts\""
      [ -n "$extra" ] && expr="$expr | $extra"
      jq "$expr" "$STATUS_DIR/status.json" > "$STATUS_DIR/status.json.tmp"
      mv "$STATUS_DIR/status.json.tmp" "$STATUS_DIR/status.json"
    }

    add_history() {
      local host="$1" status="$2" detail="''${3:-}"
      local ts
      ts=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
      local entry
      entry=$(jq -nc --arg h "$host" --arg s "$status" --arg t "$ts" --arg d "$detail" \
        '{host: $h, status: $s, time: $t, detail: $d}')
      jq --argjson e "$entry" '.history = ([$e] + .history)[:50]' \
        "$STATUS_DIR/status.json" > "$STATUS_DIR/status.json.tmp"
      mv "$STATUS_DIR/status.json.tmp" "$STATUS_DIR/status.json"
    }

    # Mark all hosts as pending
    for h in $HOSTS; do update_status "$h" "pending"; done

    # Keep service-owned git data under STATUS_DIR so the root service never
    # writes objects into the user's working repository.
    REMOTE_NAME=origin
    REMOTE_URL=$(git -c safe.directory='*' -C "$REPO" remote get-url "$REMOTE_NAME" 2>/dev/null || true)
    FETCH_URL="$REMOTE_URL"
    case "$REMOTE_URL" in
      git@*:* )
        REMOTE_HOST="''${REMOTE_URL#git@}"
        REMOTE_HOST="''${REMOTE_HOST%%:*}"
        REMOTE_PATH="''${REMOTE_URL#*:}"
        FETCH_URL="https://$REMOTE_HOST/$REMOTE_PATH"
        ;;
      ssh://git@*/* )
        REMOTE_HOST_AND_PATH="''${REMOTE_URL#ssh://git@}"
        REMOTE_HOST="''${REMOTE_HOST_AND_PATH%%/*}"
        REMOTE_PATH="''${REMOTE_HOST_AND_PATH#*/}"
        FETCH_URL="https://$REMOTE_HOST/$REMOTE_PATH"
        ;;
    esac

    if [ ! -d "$MIRROR_REPO" ]; then
      git init --bare "$MIRROR_REPO"
    fi

    git -c safe.directory='*' --git-dir="$MIRROR_REPO" fetch --prune "$FETCH_URL" \
      "+refs/heads/*:refs/remotes/$REMOTE_NAME/*"

    BUILD_REF=$(git -c safe.directory='*' -C "$REPO" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)
    if [ -z "$BUILD_REF" ]; then
      CURRENT_BRANCH=$(git -c safe.directory='*' -C "$REPO" branch --show-current 2>/dev/null || true)
      if [ -n "$CURRENT_BRANCH" ] && git -c safe.directory='*' --git-dir="$MIRROR_REPO" show-ref --verify --quiet "refs/remotes/origin/$CURRENT_BRANCH"; then
        BUILD_REF="origin/$CURRENT_BRANCH"
      elif git -c safe.directory='*' --git-dir="$MIRROR_REPO" show-ref --verify --quiet refs/remotes/origin/main; then
        BUILD_REF="origin/main"
      else
        BUILD_REF="HEAD"
      fi
    fi

    # Set up git worktree from the latest fetched ref.
    rm -rf "$WORKTREE"
    git -c safe.directory='*' --git-dir="$MIRROR_REPO" worktree prune
    git -c safe.directory='*' --git-dir="$MIRROR_REPO" worktree add --detach "$WORKTREE" "$BUILD_REF"

    cleanup() {
      git -c safe.directory='*' --git-dir="$MIRROR_REPO" worktree remove --force "$WORKTREE" 2>/dev/null || true
    }
    trap cleanup EXIT

    cd "$WORKTREE"
    git -c safe.directory='*' submodule update --init --recursive

    # Update flake inputs
    nix flake update --accept-flake-config 2>&1 || true
    git -c safe.directory='*' add flake.lock 2>/dev/null || true

    # Build each host
    for h in $HOSTS; do
      update_status "$h" "building"
      echo "=== Building $h ==="
      if STORE_PATH=$(nix build ".#nixosConfigurations.$h.config.system.build.toplevel" \
            --no-link --print-out-paths --accept-flake-config); then
        echo "Pushing $STORE_PATH to ${cfg.pushCache}"
        if attic push "${cfg.pushCache}" "$STORE_PATH"; then
          update_status "$h" "success" ".hosts[\"$h\"].store_path = \"$STORE_PATH\""
          add_history "$h" "success" "$STORE_PATH"
          echo "=== $h succeeded ==="
            else
              update_status "$h" "failed" ".hosts[\"$h\"].error = \"push failed\""
              add_history "$h" "failed" "push failed"
              FAILED=1
              echo "=== $h FAILED (push) ==="
            fi
          else
            update_status "$h" "failed" ".hosts[\"$h\"].error = \"build failed\""
            add_history "$h" "failed" "build failed"
            FAILED=1
            echo "=== $h FAILED ==="
          fi
    done

    # Save flake.lock for cached rebuilds
    cp "$WORKTREE/flake.lock" "$STATUS_DIR/flake.lock"

    # Update last_run timestamp
    now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    jq --arg t "$now" '.last_run = $t' "$STATUS_DIR/status.json" > "$STATUS_DIR/status.json.tmp"
    mv "$STATUS_DIR/status.json.tmp" "$STATUS_DIR/status.json"

        # Generate dashboard
        cp "${dashboardHtml}" "$STATUS_DIR/dashboard.html"

        exit "$FAILED"
  '';

  gcScript = pkgs.writeShellScript "nix-auto-build-gc" ''
    set -euo pipefail
    CACHE="${cfg.cachePath}"
    STATUS_DIR="${cfg.statusDir}"
    STATUS="$STATUS_DIR/status.json"

    [ -f "$STATUS" ] || exit 0

    # Collect all successful store paths
    PATHS=$(jq -r '.hosts[].store_path // empty' "$STATUS")
    [ -z "$PATHS" ] && exit 0

    # Build full closure
    KEEP=$(mktemp)
    for p in $PATHS; do
      nix-store -qR "$p" >> "$KEEP"
    done
    sort -u "$KEEP" -o "$KEEP"

    # Remove narinfos not in closure
    find "$CACHE" -name '*.narinfo' | while read -r ni; do
      sp=$(grep -m1 '^StorePath:' "$ni" | cut -d' ' -f2)
      if ! grep -qxF "$sp" "$KEEP"; then
        # Remove narinfo and its nar file
        nar=$(grep -m1 '^URL:' "$ni" | cut -d' ' -f2)
        [ -n "$nar" ] && rm -f "$CACHE/$nar"
        rm -f "$ni"
      fi
    done
    rm -f "$KEEP"
  '';
in
{
  options.nightcord.nix-auto-build = {
    enable = lib.mkEnableOption "automatic background NixOS builds";
    repoPath = lib.mkOption {
      type = lib.types.str;
      default = "/home/cuso4d/.nixos";
    };
    cachePath = lib.mkOption {
      type = lib.types.str;
      default = "/mnt/rustfs-cache";
    };
    statusDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/nix-auto-build";
    };
    calendar = lib.mkOption {
      type = lib.types.str;
      default = "*-*-* 19:00:00";
    };
    hosts = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "nightcord-laborari"
        "nightcord-lexikos"
        "nightcord-proximo"
        "nightcord-dynamica"
      ];
    };
    gcCalendar = lib.mkOption {
      type = lib.types.str;
      default = "weekly";
    };
    cachePublicKey = lib.mkOption {
      type = lib.types.str;
      description = "Public key for the binary cache signing key";
    };
    pushCache = lib.mkOption {
      type = lib.types.str;
      description = "Cache name that successful builds are pushed to.";
    };
    pushEndpoint = lib.mkOption {
      type = lib.types.str;
      description = "API endpoint of the server hosting pushCache.";
    };
    pushTokenFile = lib.mkOption {
      type = lib.types.str;
      description = "File holding the token allowed to push to pushCache.";
    };
    listenAddress = lib.mkOption {
      type = lib.types.str;
      default = "10.20.0.2";
      description = "nginx listen address (wg2 IP)";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.nix-auto-build = {
      description = "Automatic background NixOS builds";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = buildScript;
        Nice = 19;
        CPUWeight = 10;
        MemoryMax = "60%";
        TimeoutStartSec = "4h";
        LoadCredential = "attic-token:${cfg.pushTokenFile}";
      };
      wants = [
        "network-online.target"
      ];
      after = [
        "network-online.target"
      ];
      environment = lib.optionalAttrs (config.nightcord.proxy != null) {
        http_proxy = config.nightcord.proxy;
        https_proxy = config.nightcord.proxy;
        no_proxy = "attic.internal";
        NO_PROXY = "attic.internal";
      };
      path = with pkgs; [
        git
        nix
        jq
        coreutils
        findutils
        gnugrep
        attic-client
      ];
    };

    systemd.timers.nix-auto-build = {
      description = "Timer for automatic NixOS builds";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = cfg.calendar;
        Persistent = true;
      };
    };

    systemd.services.nix-auto-build-gc = {
      description = "Garbage collect nix binary cache";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = gcScript;
      };
      path = with pkgs; [
        nix
        jq
        coreutils
        findutils
        gnugrep
      ];
    };

    systemd.timers.nix-auto-build-gc = {
      description = "Timer for nix cache garbage collection";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = cfg.gcCalendar;
        Persistent = true;
      };
    };

    services.nginx.enable = true;
    services.nginx.virtualHosts."nix-auto-build.internal" = {
      listen = [
        {
          addr = cfg.listenAddress;
          port = 80;
        }
      ];
      locations."/" = {
        root = cfg.cachePath;
        extraConfig = "autoindex on;";
      };
      locations."= /dashboard" = {
        alias = "${cfg.statusDir}/dashboard.html";
      };
      locations."= /status.json" = {
        alias = "${cfg.statusDir}/status.json";
      };
    };
  };
}
