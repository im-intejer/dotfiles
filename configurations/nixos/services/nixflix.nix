{ flake, pkgs, ... }:
let
  inherit (flake) inputs;
in
{
  imports = [ inputs.nixflix.nixosModules.default ];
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
      enable = true;
      config = { };
    };

    lidarr = {
      enable = true;
      config = { };
    };

    prowlarr = {
      enable = false;
      config = { };
    };

    jellyfin = {
      enable = true;
      users = {
        admin = {
          mutable = false;
          policy.isAdministrator = true;
        };
      };
    };

    navidrome = {
      enable = true;
      users = {
        "Luke" = {
          userName = "luke";
          isAdmin = true;
        };
      };
      settings = {
        MusicFolder = "/srv/nas/media/music";
      };
    };

  };
}
