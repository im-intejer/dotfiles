# The per-user side of the desktop, niri (compositor) plus Noctalia (bar, launcher,
# notifications, lock screen). It is switched on by `me.desktop.enable`.
#
# Two situations are handled.
#   NixOS            /modules/nixos/desktop.nix installs niri and the login screen, so this file only writes the user settings.
#   other Linux      standalone Home Manager. This file also installs niri, but you must still add a "niri" session to your login manager and have working GPU drivers.
#                    The README has the details.
{
  config,
  flake,
  lib,
  pkgs,
  osConfig ? null,
  ...
}:
let
  inherit (flake) inputs;
  cfg = config.me.desktop;
  onSystem = osConfig != null; # `osConfig` only exists when Home Manager is part of a NixOS or nix-darwin system.

in
{
  # These only declare options. Nothing happens until cfg.enable is true.
  imports = [
    inputs.niri.homeModules.niri
    inputs.noctalia.homeModules.default
    ./kitty.nix
    ./noctalia.nix
    ./niri.nix
  ];

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        assertions = [
          {
            assertion = pkgs.stdenv.hostPlatform.isLinux;
            message = "me.desktop.enable needs Linux. niri and Noctalia do not run on macOS.";
          }
          {
            assertion = !onSystem || (osConfig.me.desktop.enable or false);
            message = "me.desktop.enable is on for this user, but the system desktop is off. Enable it in the host file.";
          }

        ];
      }

      # Everything below is Linux only, so macOS shows the assertion above instead of a build error.
      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        programs = {

          firefox.enable = true;
        };

        home.packages = [
          pkgs.wl-clipboard
        ]
        # On NixOS these come from the system, on other Linux the user profile has to bring them.
        ++ lib.optionals (!onSystem) [ pkgs.inter ];
        fonts.fontconfig.enable = lib.mkIf (!onSystem) true;

        home.sessionVariables.NIXOS_OZONE_WL = "1";

        # On non-NixOS Linux this fixes XDG paths and links the GPU drivers.
        targets.genericLinux.enable = lib.mkDefault (!onSystem);
      })
    ]
  );
}
