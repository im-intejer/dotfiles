{
  config,
  lib,
  pkgs,
  osConfig ? null,
  ...
}:
let
  cfg = config.me.desktop;

  # `osConfig` only exists when Home Manager is part of a NixOS or nix-darwin system.
  onSystem = osConfig != null;

  cornerRadius = 8.0;
in
{
  imports = [ ./binds.nix ];

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        assertions = [
          {
            assertion = pkgs.stdenv.hostPlatform.isLinux;
            message = "me.desktop.enable needs Linux. niri and Noctalia do not run on macOS.";
          }
        ];
      }

      # Everything below is Linux only, so macOS shows the assertion above instead of a build error.
      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {

        programs.niri = {
          # On NixOS the system already installs niri and the login session.
          enable = lib.mkDefault (!onSystem);
          # Use the niri from nixpkgs, which keeps the system and user side in sync.
          package = lib.mkDefault (if onSystem then osConfig.programs.niri.package else pkgs.niri);

          settings = {
            prefer-no-csd = true;
            hotkey-overlay.skip-at-startup = true;

            input = {
              keyboard.xkb.layout = "us";
              touchpad = {
                tap = true;
                tap-button-map = "left-right-middle";
                click-method = "button-areas";
                natural-scroll = true;
              };
            };

            layout = {
              gaps = 12; # 0;
              default-column-width.proportion = 0.5;
              preset-column-widths = [
                { proportion = 1.0 / 3.0; }
                { proportion = 1.0 / 2.0; }
                { proportion = 2.0 / 3.0; }
              ];
            };

            # Noctalia's settings window opens as a floating window, as its docs recommend.
            window-rules = [

              {
                matches = [ { app-id = "dev.noctalia.Noctalia"; } ];
                open-floating = false;
                default-column-width.fixed = 1080;
                default-window-height.fixed = 920;
              }

              {
                geometry-corner-radius = {
                  bottom-left = cornerRadius;
                  bottom-right = cornerRadius;
                  top-left = cornerRadius;
                  top-right = cornerRadius;
                };
                clip-to-geometry = true;
              }

            ];

            # Lets Noctalia activate windows and notification actions.
            debug.honor-xdg-activation-with-invalid-serial = [ ];

            # Lets X11 apps such as Steam run. niri starts it on demand.
            xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

            # Mod is the Super key. Run `niri msg action` for the full list of actions.
            # binds = (builtins.trace (lib.generators.toPretty { multiline = true; } binds) binds);
            binds = config.me.keybinds;
            # inherit binds;

          };
        };
      })
    ]
  );

}
