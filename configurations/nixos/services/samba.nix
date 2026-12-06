{ config, pkgs, ... }: {
  services = {
    samba = {
      enable = true;
      openFirewall = true;

      package = pkgs.samba4Full;

      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "server string" = "nixos-nas";
          "security" = "user";
          "min protocol" = "SMB2";

          "vfs objects" = "catia fruit streams_xattr";
          "fruit:metadata" = "stream";
          "fruit:model" = "MacSamba";
          "fruit:posix_rename" = "yes";
          "fruit:veto_appledouble" = "no";
          "fruit:nfs_aces" = "no";
          "fruit:wipe_intentionally_left_blank_rfork" = "yes";
          "fruit:delete_empty_adfiles" = "yes";
          "fruit:zero_file_id" = "yes";
          # "ea support" = "yes";

        };
        media = {
          path = "/srv/nas/media";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "create mask" = "0644";
          "directory mask" = "0775";
          "valid users" = "upwrd, @media";
        };
        mac-files = {
          path = "/srv/nas/mac";
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "create mask" = "0644";
          "directory mask" = "0775";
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
