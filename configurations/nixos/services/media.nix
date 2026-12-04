{ config, pkgs }: {
  services.navidrome = {
    enable = true;
    settings = {
      MusicFolder = "/srv/nas/media/music";
    };
  };
}
