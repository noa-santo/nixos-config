{ inputs, lib }:
[
  inputs.nix-minecraft.overlay
  inputs.fenix.overlays.default
  inputs.niri.overlays.niri
  (final: prev: {
    miri = inputs.miri.packages.${prev.stdenv.hostPlatform.system}.default;
  })
]
++ map (file: import (./. + "/${file}")) (
  builtins.filter (file: file != "default.nix" && lib.hasSuffix ".nix" file) (
    builtins.attrNames (builtins.readDir ./.)
  )
)
