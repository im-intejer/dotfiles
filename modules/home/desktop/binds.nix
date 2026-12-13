{ config, lib, ... }:
let
  terminal = lib.getExe config.programs.kitty.package;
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

  directions = [
    {
      arrow = "Left";
      vim = "H";
      focus = "focus-column-left";
      move = "move-column-left";
    }
    {
      arrow = "Right";
      vim = "L";
      focus = "focus-column-right";
      move = "move-column-right";
    }
    {
      arrow = "Up";
      vim = "K";
      focus = "focus-window-up";
      move = "move-window-up";
    }
    {
      arrow = "Down";
      vim = "J";
      focus = "focus-window-down";
      move = "move-window-down";
    }
  ];

  directionBinds = lib.listToAttrs (
    lib.concatMap (
      d:
      lib.concatMap
        (key: [
          {
            name = "Mod+${key}";
            value.action.${d.focus} = [ ];
          }
          {
            name = "Mod+Ctrl+${key}";
            value.action.${d.move} = [ ];
          }
        ])
        [
          d.arrow
          d.vim
        ]
    ) directions
  );

  xf86 = {
    AudioRaiseVolume = "volume-up";
    AudioLowerVolume = "volume-down";
    AudioMute = "volume-mute";
    MonBrightnessUp = "brightness-up";
    MonBrightnessDown = "brightness-down";
  };
  xf86Binds = lib.mapAttrs' (
    k: cmd:
    lib.nameValuePair "XF86${k}" {
      action = noctalia cmd;
      allow-when-locked = true;
    }
  ) xf86;

  staticBinds = {
    "Mod+Space" = {
      action = noctalia "panel-toggle launcher";
      hotkey-overlay.title = "App launcher";
    };
    "Mod+S".action = noctalia "panel-toggle control-center";
    "Mod+V".action = noctalia "panel-toggle clipboard";
    "Mod+X".action = noctalia "panel-toggle session";
    "Mod+Comma".action = noctalia "settings-toggle";
    "Mod+Alt+L".action = noctalia "session lock";
    "Mod+T" = {
      action.spawn = terminal;
      hotkey-overlay.title = "Open a terminal";
    };
    "Mod+Q" = {
      action.close-window = [ ];
      hotkey-overlay.title = "Close the window";
    };
    "Mod+Shift+Slash" = {
      action.show-hotkey-overlay = [ ];
      hotkey-overlay.title = "Show these shortcuts";
    };
    "Mod+Shift+E" = {
      action.quit = [ ];
      hotkey-overlay.title = "Quit niri";
    };
    "Mod+Shift+F".action.fullscreen-window = [ ];
    "Mod+Shift+Space".action.toggle-window-floating = [ ];
    "Mod+Page_Down".action.focus-workspace-down = [ ];
    "Mod+Page_Up".action.focus-workspace-up = [ ];
    "Mod+O".action.toggle-overview = [ ];
    "Mod+R".action.switch-preset-column-width = [ ];
    "Mod+F".action.maximize-column = [ ];
    "Mod+C".action.center-column = [ ];
    "Print".action.screenshot = [ ];
    "Ctrl+Print".action.screenshot-screen = [ ];
    "Alt+Print".action.screenshot-window = [ ];
  };

  binds = staticBinds // directionBinds // xf86Binds // workspaceBinds;
in
{
  options.me.keybinds = lib.mkOption {
    type = lib.types.attrs;
    default = { };
    description = "Keybinds for Noctalia";
  };
  config = {
    me.keybinds = binds;
  };
}
