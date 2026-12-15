{
  flake,
  config,
  lib,
  pkgs,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  cfg = config.me.services.samba;
in
mkService config
  {
    name = "samba";
    description = "Samba file shares for the NAS";
    # No port here. SMB is not HTTP, so nothing registers with the proxy.

    options.shares = lib.mkOption {
      default = { };
      description = "Shares to export, keyed by share name.";
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            path = lib.mkOption {
              type = lib.types.str;
              description = "Directory to export.";
            };
            users = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Allowed users. Prefix a group name with @.";
              example = [
                "upwrd"
                "@media"
              ];
            };
          };
        }
      );
    };
  }
  (_: {
    services.samba = {
      enable = true;
      openFirewall = false;
      nmbd.enable = false;
      package = pkgs.samba4Full;

      settings = lib.mkMerge [
        # Fixed settings that every share relies on.
        {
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
          };
        }

        # One section per entry in `shares`.
        (lib.mapAttrs (_: share: {
          inherit (share) path;
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "create mask" = "0644";
          "directory mask" = "0775";
          "valid users" = lib.concatStringsSep " " share.users;
        }) cfg.shares)
      ];
    };
  })
