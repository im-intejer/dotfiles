{ config, pkgs, ... }: {
  services = {
    samba = {
      enable = true;
      openFirewall = true;
      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "server string" = "nixos-nas";
          "security" = "user";
          "vfs objects" = "catia fruit streams_xattr";
          "fruit:metadata" = "stream";
          "fruit:model" = "MacSamba";
          "fruit:posix_rename" = "yes";
          "fruit:veto_appledouble" = "no";
        };
        media = {
          path = "/srv/nas/media";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "upwrd";
        };
        mac-files = {
          path = "/srv/nas/mac";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "upwrd";
        };
      };
    };

    samba-wsdd = {
      enable = true;
      openFirewall = true;
    };

  };
}
