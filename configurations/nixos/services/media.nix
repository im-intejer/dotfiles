{
  config,
  pkgs,
  lib,
  ...
}:
let
  musicDir = "/srv/nas/media/music";
in

{
  users.groups.media = { };
  # users.users.aurral.extraGroups = [ "media" ];
  users.users.navidrome.extraGroups = [ "media" ];

  systemd.tmpfiles.rules = [
    "d ${musicDir} 2775 media -"
  ];

  services = {
    navidrome = {
      enable = true;
      group = "media";
      openFirewall = true;
      settings = {
        Address = "0.0.0.0";
        Port = 4533;
        MusicFolder = musicDir;
        AutoImportPlaylists = true;
        Scanner.PurgeMissing = "full";
      };
    };

    # aurral = {
    #   enable = true;
    #   port = 3001;
    #   group = "media";
    #   openFirewall = true;

    #   dataDir = "/var/lib/aurral";
    #   directories = [ musicDir ];

    #   environment = {
    #     FILE_BROWSE_ROOTS = musicDir;
    #     LIBRARY_FOLDER = musicDir;
    #   };
    # };
  };
  # systemd.services.aurral.serviceConfig = {
  #   UMask = lib.mkForce "0002";
  #   ReadWritePaths = [ "/srv/nas/media/music" ];
  # };
}
