{ config, pkgs, ... }: {
  services = {
    navidrome = {
      enable = true;
      openFirewall = true;
      settings = {
        Address = "0.0.0.0";
        MusicFolder = "/srv/nas/media/music";
      };
    };

    aurral = {
      enable = true;
      dataDir = "/var/lib/aurral";
      openFirewall = true;
      directories = [ "/srv/nas/media/music" ];
    };
  };
}
