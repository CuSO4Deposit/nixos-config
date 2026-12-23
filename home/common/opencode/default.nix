{
  pkgs,
  lib,
  config,
  ...
}:

let
  cfg = config.nightcord.opencode;
  mcpCommands =
    lib.optionalAttrs (cfg.serperMcp != null) {
      serper = [ cfg.serperMcp ];
    }
    // lib.optionalAttrs (cfg.dejaMcp != null) {
      deja = [ cfg.dejaMcp ];
    };
in

{
  options.nightcord.opencode.serperMcp = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Path to the serper MCP binary, set by hosts that provision the API key.";
  };

  options.nightcord.opencode.dejaMcp = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Path to the deja MCP binary, set by hosts that provision deja-vu.";
  };

  config = {
    xdg.configFile."opencode/cli.json".text = builtins.toJSON {
      "$schema" = "https://opencode.ai/v2/cli.json";
      theme = {
        name = "tokyonight";
        mode = "dark";
      };
      keybinds = {
        leader = "ctrl+x";
        "app.exit" = "ctrl+c,<leader>q";
        "command.palette.show" = "ctrl+p";
        "prompt.editor" = "ctrl+g";
        "session.first" = "none";
        "session.last" = "ctrl+alt+g";
        "session.half.page.up" = "ctrl+u";
        "session.half.page.down" = "ctrl+d";
        "input.delete.to.line.start" = "none";
        "input.delete" = "delete,shift+delete";
        "session.delete" = "<leader>d";
        "queued_prompt.delete" = "<leader>d";
      };
      leader.timeout = 2000;
      scroll = {
        speed = 3;
        acceleration = false;
      };
      attention = {
        notifications = true;
        sound = true;
        volume = 0.4;
        sound_pack = "opencode.default";
        sounds = {
          error = "./sounds/error.mp3";
        };
      };
      diffs.wrap = "word";
      session = {
        sidebar = "auto";
        scrollbar = false;
        thinking = "show";
      };
      animations = true;
      mouse = true;
    };

    xdg.configFile."opencode/opencode.jsonc".text = builtins.toJSON (
      {
        "$schema" = "https://opencode.ai/config.json";
        lsp = {
          pyright = {
            command = [
              "${pkgs.pyright}/bin/pyright-langserver"
              "--stdio"
            ];
            extensions = [
              ".py"
              ".pyi"
            ];
          };
        };
        formatter = {
          prettier = {
            command = [
              "${pkgs.prettier}/bin/prettier"
              "--write"
              "$FILE"
            ];
            extensions = [
              ".md"
              ".json"
              ".jsonc"
              ".yaml"
              ".yml"
              ".html"
              ".css"
            ];
          };
        };
      }
      // lib.optionalAttrs (mcpCommands != { }) {
        mcp = lib.mapAttrs (_: command: {
          type = "local";
          inherit command;
        }) mcpCommands;
      }
    );

    xdg.configFile."opencode/AGENTS.md".source = config.nightcord.agents.instructions;

    xdg.configFile."opencode/agents/research.md".source = ./agents/research.md;

    xdg.configFile."opencode/agents/code.md".source = ./agents/code.md;
  };
}
