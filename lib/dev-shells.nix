{
  inputs,
  lib,
  pkgs,
}:
let
  dir = ../dev-shells;
in
builtins.listToAttrs (
  map
    (file: {
      name = lib.removeSuffix ".nix" file;
      value = (import (dir + "/${file}") { inherit pkgs inputs; }).shell;
    })
    (builtins.filter (lib.hasSuffix ".nix") (builtins.attrNames (builtins.readDir dir)))
)
