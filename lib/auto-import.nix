{ lib }:
let
  tags = import ./tags.nix { inherit lib; };

  nixFiles =
    dir:
    builtins.filter (f: lib.hasSuffix ".nix" (toString f) && baseNameOf f != "all.nix") (
      lib.filesystem.listFilesRecursive dir
    );

  wanted =
    active: file:
    let
      firstLine = builtins.head (lib.splitString "\n" (builtins.readFile file));
    in
    if lib.hasPrefix "# no-auto-import" firstLine then
      false
    else if lib.hasPrefix "# tags:" firstLine then
      lib.all (t: lib.elem t active) (
        lib.splitString "," (builtins.replaceStrings [ " " ] [ "" ] (lib.removePrefix "# tags:" firstLine))
      )
    else
      true;
in
{
  # spec = null is the base system
  filesFor = dir: meta: spec: builtins.filter (wanted (tags.resolve meta spec)) (nixFiles dir);
}
