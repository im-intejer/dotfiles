# Declares which users a machine has, for both NixOS and nix-darwin.
#
# A host describes each user in one place, for example
#   me.users.upwrd = {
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

  shellPackages = {
    bash = pkgs.bashInteractive;
    inherit (pkgs) zsh;
    inherit (pkgs) fish;
  };

  # Shells that have a system-level `programs.<name>.enable` switch.
  # bash is always present, so it has none.
  shellsWithSystemModule = [
    "zsh"
    "fish"
  ];

  usedShells = lib.unique (lib.mapAttrsToList (_: u: u.shell) config.me.users);

in
{
  options.me.users = lib.mkOption {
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
          shell = lib.mkOption {
            type = lib.types.enum (lib.attrNames shellPackages);
            default = "zsh";
            description = "Login shell of this user. Ignored on macOS, where the account shell is a system setting.";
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
        assertion = config.me.users != { };
        message = "Set `me.users` in your host file, otherwise nobody can log in.";
      }
    ]
    ++ lib.mapAttrsToList (name: _: {
      assertion = builtins.pathExists (homeFile name);
      message = "me.users.${name} needs a Home Manager file at configurations/home/${name}.nix";
    }) config.me.users;

    # For home-manager to work.
    # https://github.com/nix-community/home-manager/issues/4026#issuecomment-1565487545
    users.users = lib.mapAttrs (
      name: u:
      if isDarwin then
        { home = "/Users/${name}"; }
      else
        {
          isNormalUser = true;
          shell = shellPackages.${u.shell};
          extraGroups = lib.unique (
            lib.optional u.admin "wheel"
            ++ lib.optional config.networking.networkmanager.enable "networkmanager"
            ++ u.extraGroups
          );
          openssh.authorizedKeys.keys = u.sshKeys;
        }
    ) config.me.users;

    # Names are static (they come from a fixed list). Only the values depend on the users.
    programs = lib.genAttrs shellsWithSystemModule (shell: {
      enable = lib.mkIf (lib.elem shell usedShells) true;
    });

    home-manager.users = lib.mapAttrs (name: u: {
      imports = [
        (homeFile name)
        u.home
      ];
      # Static names again. Each shell is switched on only for users who picked it.
      programs = lib.genAttrs (lib.attrNames shellPackages) (shell: {
        enable = lib.mkIf (u.shell == shell) (lib.mkDefault true);
      });
    }) config.me.users;

    nix = {
      extra-substituters = [
        "https://nix-community.cachix.org"
        "https://cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
      ];

      # All users can add Nix caches.
      settings.trusted-users = [ "root" ] ++ lib.attrNames config.me.users;

      # nixos-unified sets this as a plain string, which current nixpkgs rejects.
      # A list at normal priority overrides its default.
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
}
