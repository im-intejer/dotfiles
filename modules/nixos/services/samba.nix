{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.me.services.samba;
in
{
  options.me.services.samba.enable = lib.mkEnableOption "Samba file shares for the NAS";

  # SMB is not HTTP, so it cannot sit behind the reverse proxy and keeps its own firewall rules.
  config = lib.mkIf cfg.enable {
    systemd.services.samba-smbd = {
      after = [ "tailscaled.service" ];
      wants = [ "tailscaled.service" ];
    };

    services = {
      samba = {
        enable = true;
        openFirewall = false;
        nmbd.enable = false;

        package = pkgs.samba4Full;

        settings = {
          global = {
            "workgroup" = "WORKGROUP";
            "server string" = "nixos-nas";
            "security" = "user";
            "min protocol" = "SMB2";

            "interfaces" = "lo tailscale0";
            "bind interfaces only" = "yes";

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

    };
  };
}
