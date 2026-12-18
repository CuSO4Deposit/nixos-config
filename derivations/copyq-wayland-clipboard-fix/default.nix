{ pkgs }:
# Backport of upstream commit 73b9fe63 (PR #3742); not in CopyQ 17.0.0.
# Remove when CopyQ reaches a release containing that fix: delete this
# directory, drop the copyq-wayland-clipboard-fix let binding and the
# services.copyq.package override in home/linux/default.nix.
pkgs.copyq.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./wayland-clipboard-mime-lifetime.patch
  ];
})
