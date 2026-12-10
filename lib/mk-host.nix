{
  inputs,
  lib,
  pkgs,
  system,
}:
host:
let
  tagsLib = import ./tags.nix { inherit lib; };
  metaPath = ../hosts/${host}/meta.nix;
  meta =
    if builtins.pathExists metaPath then
      import metaPath
    else
      throw "hosts/${host}/meta.nix is required and must define mainUser";
  hostTags = tagsLib.flatten (meta.tags or [ ]);
  homePath = ../hosts/${host}/home.nix;
in
lib.nixosSystem {
  inherit system;
  specialArgs = {
    inherit inputs hostTags;
    hostMeta = meta;
  };
  modules = [
    ../modules/all.nix
    {
      networking.hostName = lib.mkDefault host;
      mainUser = meta.mainUser or (throw "hosts/${host}/meta.nix must define mainUser");
      styling.name = meta.theme or "vibrant-wave";
    }
    ../hosts/${host}/configuration.nix
    { nixpkgs = { inherit pkgs; }; }
    ../hosts/${host}/hardware-configuration.nix
    inputs.nix-minecraft.nixosModules.minecraft-servers
    inputs.niri.nixosModules.niri
    inputs.stylix.nixosModules.stylix
    inputs.sops-nix.nixosModules.sops
    inputs.home-manager.nixosModules.home-manager
    (
      { config, ... }:
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          extraSpecialArgs = {
            inherit inputs hostTags;
            hostMeta = meta;
          };
          users.${config.mainUser} =
            { osConfig, ... }:
            {
              imports = [ ../home-modules/all.nix ] ++ lib.optional (builtins.pathExists homePath) homePath;
              home = {
                username = osConfig.mainUser;
                homeDirectory = "/home/${osConfig.mainUser}";
                stateVersion = osConfig.system.stateVersion;
              };
            };
        };
      }
    )
  ];
}
