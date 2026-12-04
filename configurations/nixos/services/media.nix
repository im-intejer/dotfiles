{ config, pkgs }: {
  services.navidrome = {
    enable = true;
    openFirewall = true;
    settings = {
      MusicFolder = "/srv/nas/media/music";
    };
  };
}
