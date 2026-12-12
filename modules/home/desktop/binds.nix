{
  config,
  lib,
  pkgs,
  ...
}:

let
  terminal = lib.getExe config.programs.kitty.package;

  # Runs a Noctalia IPC command, for example `noctalia "panel-toggle launcher"`.
  # The full path means keys keep working even if the user profile is not on niri's PATH.
  noctalia = cmd: { spawn-sh = "${lib.getExe config.programs.noctalia.package} msg ${cmd}"; };

  workspaceBinds = lib.listToAttrs (
    lib.concatMap (n: [
      {
        name = "Mod+${toString n}";
        value.action.focus-workspace = n;
      }
      {
        name = "Mod+Shift+${toString n}";
        value.action.move-column-to-workspace = n;
      }
    ]) (lib.range 1 9)
  );

  flattenBinds =
    strip: prefix: set:
    lib.concatMapAttrs (
      name: value:
      let
        suffix = "+";
        newPrefix =
          if prefix == "" then
            name
          else if strip then
            let
              stripped_prefix = builtins.replaceStrings [ suffix ] [ "" ] prefix;
            in
            "${stripped_prefix}${name}"

          else
            "${prefix}${name}";

        isBranch = lib.hasSuffix suffix name;
      in
      if isBranch then flattenBinds strip newPrefix value else { ${newPrefix} = value; }
    ) set;

  regularBinds = flattenBinds false "" {
    # Noctalia. Run `noctalia msg --help` for every command.
    "Mod+" = {
      "Space" = {
        action = noctalia "panel-toggle launcher";
        hotkey-overlay.title = "App launcher";
      };
      "S".action = noctalia "panel-toggle control-center";
      "V".action = noctalia "panel-toggle clipboard";
      "X".action = noctalia "panel-toggle session";

      "T" = {
        action.spawn = terminal;
        hotkey-overlay.title = "Open a terminal";
      };
      "Q" = {
        action.close-window = [ ];
        hotkey-overlay.title = "Close the window";
      };
      "Comma".action = noctalia "settings-toggle";

      # Move around. Arrow keys and vim keys both work.
      "Left".action.focus-column-left = [ ];
      "Right".action.focus-column-right = [ ];
      "Up".action.focus-window-up = [ ];
      "Down".action.focus-window-down = [ ];
      "H".action.focus-column-left = [ ];
      "L".action.focus-column-right = [ ];
      "K".action.focus-window-up = [ ];
      "J".action.focus-window-down = [ ];

      # Rearrange
      "Ctrl+" = {
        "Left".action.move-column-left = [ ];
        "Right".action.move-column-right = [ ];
        "Up".action.move-window-up = [ ];
        "Down".action.move-window-down = [ ];
        "H".action.move-column-left = [ ];
        "L".action.move-column-right = [ ];
        "K".action.move-window-up = [ ];
        "J".action.move-window-down = [ ];
      };

      "Alt+" = {
        "L".action = noctalia "session lock";
      };
      "Shift+" = {
        "Slash" = {
          action.show-hotkey-overlay = [ ];
          hotkey-overlay.title = "Show these shortcuts";
        };
        "E" = {
          action.quit = [ ];
          hotkey-overlay.title = "Quit niri";
        };
        "F".action.fullscreen-window = [ ];
        "Space".action.toggle-window-floating = [ ];
      };

      # Workspaces and overview
      "Page_Down".action.focus-workspace-down = [ ];
      "Page_Up".action.focus-workspace-up = [ ];
      "O".action.toggle-overview = [ ];

      # Window size
      "R".action.switch-preset-column-width = [ ];
      "F".action.maximize-column = [ ];
      "C".action.center-column = [ ];
    };

    # Screenshots
    "Print".action.screenshot = [ ];
    "Ctrl+" = {
      Print.action.screenshot-screen = [ ];
    };
    "Alt+" = {
      "Print" = {
        action.screenshot-window = [ ];
      };
    };
  };

  XF86Binds = flattenBinds true "" {
    "XF86+" = {
      "AudioRaiseVolume" = {
        action = noctalia "volume-up";
        allow-when-locked = true;
      };
      "AudioLowerVolume" = {
        action = noctalia "volume-down";
        allow-when-locked = true;
      };
      "AudioMute" = {
        action = noctalia "volume-mute";
        allow-when-locked = true;
      };
      "MonBrightnessUp" = {
        action = noctalia "brightness-up";
        allow-when-locked = true;
      };
      "MonBrightnessDown" = {
        action = noctalia "brightness-down";
        allow-when-locked = true;
      };
    };
  };

  binds = regularBinds // XF86Binds // workspaceBinds;
in
{
  options.me.keybinds = lib.mkOption {
    type = lib.types.attrs;
    default = { };
    description = "Keybinds for noctalia";
  };
  config =
    lib.mkIf config.me.desktop.enable
    && pkgs.stdenv.hostPlatform.isLinux {
      me.keybinds = binds;
    };
}
