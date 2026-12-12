{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.me.desktop;

in
{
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
        programs.kitty = {
          # Apps and helpers the desktop expects.
          enable = true;
          extraConfig = ''
            include themes/noctalia.conf
          '';

          settings = {
            background_opacity = "0.85";
            background_blur = "32";
          };
        };
      })
    ]
  );
}
