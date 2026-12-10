{
  lib,
  pkgs,
  hostMeta,
  ...
}:
let
  tags = import ../../lib/tags.nix { inherit lib; };
  auto = import ../../lib/auto-import.nix { inherit lib; };
  specs = hostMeta.specialisations or { };

  diff =
    dir: spec:
    let
      base = auto.filesFor dir hostMeta null;
      this = auto.filesFor dir hostMeta spec;
    in
    {
      imports = lib.subtractLists base this;
      disabledModules = lib.subtractLists this base;
    };
in
{
  options.host.tags = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    description = ''
      Active tags of the running system/specialisation. Modules should read this
      (or osConfig.host.tags) instead of the `hostTags` specialArg, which only
      reflects the base system.
    '';
  };

  config = {
    host.tags = lib.mkDefault (tags.resolve hostMeta null);

    # catch typos like removing a tag the host doesn't have
    assertions = lib.concatLists (
      lib.mapAttrsToList (
        name: s:
        map (t: {
          assertion = lib.elem t (tags.resolve hostMeta null);
          message = "specialisation '${name}' removes unknown tag '${t}'";
        }) (s.remove or [ ])
      ) specs
    );

    specialisation = lib.mapAttrs (
      name: _:
      let
        sys = diff ../. name;
        hm = diff ../../home-modules name;
      in
      {
        configuration = {
          inherit (sys) imports disabledModules;
          specialisation = lib.mkForce { }; # no nesting
          system.nixos.tags = [ name ];
          host.tags = lib.mkForce (tags.resolve hostMeta name);
          # hostMeta, not config.mainUser: config in an attribute name recurses
          home-manager.users.${hostMeta.mainUser} = { inherit (hm) imports disabledModules; };
        };
      }
    ) specs;

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "specialize" ''
        base=/nix/var/nix/profiles/system
        name="''${1:-base}"
        if [ "$name" = base ]; then
          exec sudo "$base/bin/switch-to-configuration" switch
        fi
        if [ ! -x "$base/specialisation/$name/bin/switch-to-configuration" ]; then
          echo "unknown specialisation '$name', available: base ${toString (lib.attrNames specs)}" >&2
          exit 1
        fi
        exec sudo "$base/specialisation/$name/bin/switch-to-configuration" switch
      '')
    ];
  };
}
