{ pkgs, inputs, ... }:
let
  firefox-addons = inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system};
  containers = {
    Default = {
      color = "pink";
      icon = "circle";
      id = 1;
    };
    TUM = {
      color = "blue";
      icon = "circle";
      id = 2;
    };
    BiVi = {
      color = "purple";
      icon = "circle";
      id = 3;
    };
  };
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen.desktop";
      "x-scheme-handler/http" = "zen.desktop";
      "x-scheme-handler/https" = "zen.desktop";
      "x-scheme-handler/about" = "zen.desktop";
      "x-scheme-handler/unknown" = "zen.desktop";
    };
  };

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    policies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
      DontCheckDefaultBrowser = true;
    };
    profiles.default = {
      settings = {
        "zen.workspaces.continue-where-left-off" = true;
        "zen.view.compact.hide-tabbar" = true;
        "zen.urlbar.behavior" = "float";
        "zen.welcome-screen.seen" = true;
      };

      containersForce = true;
      inherit containers;

      spacesForce = true;
      spaces = {
        "General" = {
          position = 1000;
          icon = "⌂";
          theme = {
            type = "gradient";
            colors = [
              {
                red = 252;
                green = 5;
                blue = 136;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 0.8;
            texture = 0.6;
          };
          container = containers.Default.id;
        };
        "TUM" = {
          position = 1000;
          icon = "T";
          theme = {
            type = "gradient";
            colors = [
              {
                red = 0;
                green = 150;
                blue = 250;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 0.8;
            texture = 0.6;
          };
          container = containers.TUM.id;
        };
        "BiVi" = {
          position = 1000;
          icon = "⋈";
          theme = {
            type = "gradient";
            colors = [
              {
                red = 153;
                green = 2;
                blue = 229;
                algorithm = "floating";
                type = "explicit-lightness";
                lightness = 50;
              }
            ];
            opacity = 0.8;
            texture = 0.6;
          };
          container = containers.BiVi.id;
        };
      };

      extensions.packages = with firefox-addons; [
        ublock-origin
        bitwarden
      ];

      search = {
        force = true;
        default = "ddg";
        engines = {
          mynixos = {
            name = "My NixOS";
            urls = [
              {
                template = "https://mynixos.com/search?q={searchTerms}";
                params = [
                  {
                    name = "query";
                    value = "searchTerms";
                  }
                ];
              }
            ];
            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@nx" ];
          };
          github = {
            name = "GitHub Search";
            urls = [
              {
                template = "https://github.com/search?q={searchTerms}";
              }
            ];
            definedAliases = [ "@gh" ];
          };
        };
      };
    };
  };
}
