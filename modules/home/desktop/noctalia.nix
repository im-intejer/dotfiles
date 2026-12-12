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
        # Shell
        programs.noctalia = {
          enable = true;
          # Start the shell with the graphical session.
          systemd.enable = true;
          # Anything left out keeps Noctalia's default. The file is checked when you build, and
          # every setting is documented in the example.toml in the noctalia repo.
          # Changes made in the shell's settings window (Mod+Comma) persist on top of this.
          settings = {
            shell = {
              font_family = "Inter";
              # Show authentication prompts, for example when mounting a drive.
              polkit_agent = true;
              time_format = "{:%I:%M %p}";

              panel = {
                transparency_mode = "soft";

                wallpaper_placement = "floating";

                control_center_placement = "floating";
                open_near_click_control_center = true;

                clipboard_placement = "floating";
                clipboard_position = "auto";
                open_near_click_clipboard = true;
              };
            };

            theme = {
              terminal_colors = "standard";
              templates = {
                enable_builtin_templates = true;
                builtin_ids = [
                  "niri"
                  "gtk3"
                  "gtk4"
                  "qt"
                  "kitty"
                  "helix"
                  "btop"
                ];
              };
            };

            dock.enabled = false;

            bar.default = {
              enabled = true;
              position = "top";
              auto_hide = false;
              reserve_space = true;
              radius = 0;
              concave_edge_corners = false;
              thickness = 34;
              background_opacity = 0.22;
              widget_spacing = 15;
              shadow = false;

              start = [ "workspaces" ];
              center = [ "" ];
              end = [
                "Media"
                "Tray"
                "Clipboard"
                "Battery"
                "Bluetooth"
                "Network"
                "Notifications"
                "Clock"
              ];

              dead_zone.actions.left = "panel-toggle control-center home";

            };
            widget = {

              media = {
                title_scroll = "always";
                hide_when_no_media = true;
              };

              network = {
                show_label = false;
              };
            };

          };
        };
      })
    ]
  );

}
