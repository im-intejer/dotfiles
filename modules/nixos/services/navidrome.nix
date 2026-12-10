{ config, lib, ... }:
let
  cfg = config.me.services.navidrome;
  musicDir = "/srv/nas/media/music";
  port = 4533;
in
{
  options.me.services.navidrome.enable = lib.mkEnableOption "Navidrome music server";

  config = lib.mkIf cfg.enable {
    users.groups.media = { };
    # users.users.navidrome.extraGroups = [ "media" ];

    systemd.tmpfiles.rules = [
      "d ${musicDir} 2775 root media -"
    ];

    services.navidrome = {
      enable = true;
      group = "media";
      # No openFirewall. Caddy is the way in.
      settings = {
        Address = "127.0.0.1";
        Port = port;
        MusicFolder = musicDir;
        AutoImportPlaylists = true;
        Scanner.PurgeMissing = "full";
      };
    };

    me.proxy.services.navidrome = port;
  };
}
