{
  config,
  flake,
  pkgs,
  ...
}:
let
  inherit (flake) inputs;
in
{
  imports = [
    inputs.nixflix.nixosModules.default
    inputs.sops-nix.nixosModules.sops
  ];

  sops.secrets = {
    "services/media/radarr/api" = {};
    "services/media/lidarr/api" = {};
    "services/media/aurral/api" = {};
    "users/luke/password" = {};
  };
  
  nixflix = {
    enable = true;
    mediaDir = "/srv/nas/media";
    stateDir = "/srv/nas/.state";

    theme = {
      enable = true;
      name = "catppuccin-mocha";
    };

    nginx = {
      enable = true;
      addHostsEntries = true;
    };

    postgres.enable = true;

    recyclarr = {
      enable = true;
      cleanupUnmanagedProfiles.enable = true;
    };

    radarr = {
      enable = false;
      config = {
        apiKey._secret = config.sops.secrets."services/media/radarr/api".path;
      };
    };

    lidarr = {
      enable = true;
      config = {
        apiKey._secret = config.sops.secrets."services/media/lidarr/api".path;
        hostConfig.password._secret = config.sops.secrets."users/luke/password".path;
      };
    };

    prowlarr = {
      enable = false;
      config = { };
    };

    jellyfin = {
      enable = false;
      users = {
        admin = {
          mutable = false;
          policy.isAdministrator = true;
        };
      };
    };

    aurral = {
      enable = true;
      apiKey._secret = config.sops.secrets."services/media/aurral/api".path;
      settings.users.admin = {
        username = "luke";
        role = "admin";
        password._secret = config.sops.secrets."users/luke/password".path;
      };
    };

    navidrome = {
      enable = true;
      openFirewall = true;
      users = {
        "Luke" = {
          userName = "luke";
          isAdmin = true;
          password._secret = config.sops.secrets."users/luke/password".path;
        };
      };
      settings = {
        MusicFolder = "/srv/nas/media/music";
      };
    };

  };
}
