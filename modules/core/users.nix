{
  pkgs,
  lib,
  config,
  ...
}:
let
  isDocker = builtins.elem "docker" config.host.tags;
  isPodman = builtins.elem "podman" config.host.tags;
in
{
  options = {
    mainUser = lib.mkOption {
      type = lib.types.str;
      description = "The main user of the system";
    };
  };

  config = {
    sops.secrets."user_password_hash" = {
      neededForUsers = true;
    };

    users.users.${config.mainUser} = {
      hashedPasswordFile = config.sops.secrets."user_password_hash".path;
      isNormalUser = true;
      description = lib.mkDefault config.mainUser;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "input"
      ]
      ++ lib.optionals isDocker [ "docker" ]
      ++ lib.optionals isPodman [ "podman" ];
      shell = pkgs.fish;
    };
  };
}
