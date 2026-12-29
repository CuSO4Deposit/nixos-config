# TODO

## Separate shared defaults from platform and host configuration

NixOS hosts inherit a baseline from
[modules/linux/base.nix](./modules/linux/base.nix). For nix-darwin and
standalone Home Manager, some defaults live alongside machine-specific
settings in [hosts/neo/default.nix](./hosts/neo/default.nix) and
[hosts/racknerd/home.nix](./hosts/racknerd/home.nix). This makes it hard to
tell which settings a new host should inherit and which differences are
intentional.

Adding `nh` made this visible. We had to express the same decision in three
places to enable the tool and point it at `~/.nixos`.

- [ ] Review the defaults in each entry point, including Nix features, CLI
  tools, and shell settings. Identify what belongs across platforms, what
  applies to a particular platform or role, and what is specific to one host.
- [ ] Build on [lib/common.nix](./lib/common.nix) and
  [home/common/](./home/common/) to define each shared default once. Give
  each platform a reusable entry point that new hosts can import through
  [flake.nix](./flake.nix). Account for NixOS servers without Home Manager
  and standalone Home Manager users without system-level control.
- [ ] Compare the effective settings with `nix eval` before and after the
  refactor across all six configurations. Preserve package installation
  scope, host overrides, and intentional differences between platforms.
