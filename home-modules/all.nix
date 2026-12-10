{ lib, hostMeta, ... }:
{
  imports = (import ../lib/auto-import.nix { inherit lib; }).filesFor ./. hostMeta null;
}
