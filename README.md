# ❄ My NixOS Config ❄

[![Made with NixVim](https://img.shields.io/badge/Made_with-NixVim-7eb6e1.svg?style=flat-square&logo=neovim&logoColor=white)](https://github.com/nix-community/nixvim)
[![NixOS Unstable](https://img.shields.io/badge/NixOS-27.05pre-5277C3.svg?style=flat-square&logo=NixOS&logoColor=white)](https://nixos.org)
[![Total Time](https://wakapi.depoze.xyz/api/badge/CuSO4D/interval:any/project:.nixos)](https://wakapi.dev)
[![License: CC0-1.0](https://img.shields.io/badge/License-CC0_1.0-lightgrey.svg?style=flat-square)](https://creativecommons.org/publicdomain/zero/1.0/)

One Nix Flake that builds everything I run: NixOS desktops and a server, an
Ubuntu VPS through standalone home-manager, and a Mac through nix-darwin.

## What's in here

The NixOS desktops and the server come from `mkDesktop` and `mkServer` in
[`flake.nix`](./flake.nix). The Ubuntu VPS gets a standalone home-manager
generation copied over SSH (`just switch-hm`), and the Mac uses nix-darwin.
Each host's last-applied `flake.lock` is kept under `locks/<host>/`.

The server also runs an Attic binary cache on S3/RustFS for the LAN. On the
client, [`internal-cache.nix`](./modules/linux/internal-cache.nix) shortens
substituter timeouts and falls back to public mirrors.

## License

CC0 1.0. Take anything useful.
