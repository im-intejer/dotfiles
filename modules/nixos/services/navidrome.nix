{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  musicDir = "/srv/nas/media/music";
in
mkService config
  {
    name = "navidrome";
    description = "Navidrome music server";
  }
  (port: {
    users.groups.media = { };
    services.navidrome = {
      enable = true;
      group = "media";
      settings = {
        Address = "127.0.0.1";
        Port = port;
        MusicFolder = musicDir;
      };
    };
  })
