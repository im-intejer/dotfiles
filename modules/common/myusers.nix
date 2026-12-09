# Declares which users a machine has, for both NixOS and nix-darwin.
#
# A host describes each user in one place, for example
#   myusers.upwrd = {
#     admin = true;
#     extraGroups = [ "media" ];
#     sshKeys = [ "ssh-ed25519 AAAA... me@laptop" ];
#   };
#
# Each name needs a Home Manager file at configurations/home/<name>.nix.
{
  flake,
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (flake.inputs) self;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  homeFile = name: self + /configurations/home/${name}.nix;
in
{
  options.myusers = lib.mkOption {
    default = { };
    description = "Users of this machine, keyed by username.";
    example = lib.literalExpression ''
      {
        upwrd = {
          admin = true;
          extraGroups = [ "media" ];
          home.me.desktop.enable = false;
        };
      }
    '';
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          admin = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Administrator rights (the wheel group, so sudo works). Ignored on macOS.";
          };
          extraGroups = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = ''
              Extra groups on top of the automatic ones. The wheel group comes from
              `admin`, and networkmanager is added whenever NetworkManager is enabled.
              Ignored on macOS.
            '';
          };
          sshKeys = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = "Public keys allowed to log in over SSH. Ignored on macOS.";
          };
          home = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
            description = ''
              Extra Home Manager settings for this user on this machine only.
              They are layered on top of configurations/home/<name>.nix.
            '';
          };
        };
      }
    );
  };

  config = {
    assertions = [
      {
        assertion = config.myusers != { };
        message = "Set `myusers` in your host file, otherwise nobody can log in.";
      }
    ]
    ++ lib.mapAttrsToList (name: _: {
      assertion = builtins.pathExists (homeFile name);
      message = "myusers.${name} needs a Home Manager file at configurations/home/${name}.nix";
    }) config.myusers;

    # For home-manager to work.
    # https://github.com/nix-community/home-manager/issues/4026#issuecomment-1565487545
    users.users = lib.mapAttrs (
      name: u:
      if isDarwin then
        { home = "/Users/${name}"; }
      else
        {
          isNormalUser = true;
          extraGroups = lib.unique (
            lib.optional u.admin "wheel"
            ++ lib.optional config.networking.networkmanager.enable "networkmanager"
            ++ u.extraGroups
          );
          openssh.authorizedKeys.keys = u.sshKeys;
        }
    ) config.myusers;

    home-manager.users = lib.mapAttrs (name: u: {
      imports = [
        (homeFile name)
        u.home
      ];
    }) config.myusers;

    # All users can add Nix caches.
    nix.settings.trusted-users = [ "root" ] ++ lib.attrNames config.myusers;
  };
}
