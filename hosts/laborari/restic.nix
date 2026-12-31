{ config, ... }:
{
  nightcord.restic-backup = {
    enable = true;
    paths = [
      "/home/cuso4d/syncthing"
      "/var/lib/terraria"
      "/var/lib/terraria2"
      "/var/lib/atticd"

      "/home/cuso4d/Documents"
      "/home/cuso4d/Pictures"

      "/home/cuso4d/.ssh"
      "/home/cuso4d/.config"

      "/home/cuso4d/.wakatime"
      "/home/cuso4d/.zsh_history"
      "/home/cuso4d/.local/share/cuso4d"
      "/home/cuso4d/.local/share/hmcl"
      "/home/cuso4d/.minecraft"
      config.nightcord.deja-vu.archiveDir
    ];

    exclude = [
      # GitHub-hosted; the ghorg mirror already carries it.
      "/home/cuso4d/Documents/logseq"
      "/home/cuso4d/Documents/Logseq"
      "/home/cuso4d/.config/Logseq"

      # Chat app local stores the user opted out of.
      "/home/cuso4d/.config/QQ"
      "/home/cuso4d/.config/LarkShell"

      # HMCL account tokens and machine-local Java cache.
      "/home/cuso4d/.local/share/hmcl/accounts.json"
      "/home/cuso4d/.local/share/hmcl/private"
      "/home/cuso4d/.local/share/hmcl/javaCache.json"

      # Minecraft maps, caches, logs and re-downloadable files.
      "/home/cuso4d/.minecraft/saves"
      "/home/cuso4d/.minecraft/versions/*/saves"
      "/home/cuso4d/.minecraft/assets"
      "/home/cuso4d/.minecraft/libraries"
      "/home/cuso4d/.minecraft/cache"
      "/home/cuso4d/.minecraft/.fabric"
      "/home/cuso4d/.minecraft/versions/*/.fabric"
      "/home/cuso4d/.minecraft/logs"
      "/home/cuso4d/.minecraft/crash-reports"
      "/home/cuso4d/.minecraft/screenshots"
      "/home/cuso4d/.minecraft/downloads"
      "/home/cuso4d/.minecraft/versions/*/*.jar"
      "/home/cuso4d/.minecraft/versions/*/natives-*"
      "/home/cuso4d/.minecraft/versions/*/logs"
      "/home/cuso4d/.minecraft/versions/*/crash-reports"
      "/home/cuso4d/.minecraft/versions/*/cache"
      "/home/cuso4d/.minecraft/versions/*/screenshots"
      "/home/cuso4d/.minecraft/versions/*/downloads"
      "/home/cuso4d/.minecraft/versions/*/hs_err_pid*.log"

      "**/node_modules"
      "**/.venv"
      "**/__pycache__"
    ];
  };
}
