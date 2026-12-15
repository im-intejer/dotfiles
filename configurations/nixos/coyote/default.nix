# Apply this config with `just run` or `sudo nixos-rebuild switch --flake .#coyote`

# Coyote is an HP EliteDesk 800 G4 running NixOS.

{
  config,
  flake,
  lib,
  ...
}:
let
  inherit (flake) inputs;
  inherit (inputs) self;

  hf = repo: file: {
    inherit repo;
    inherit file;
  };

  inGroup = g: lib.attrNames (lib.filterAttrs (_: u: lib.elem g u.extraGroups) config.me.users);

in
{
  imports = [
    self.nixosModules.default
    ./configuration.nix
  ];

  me = {
    pubkeys.ssh = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDzJR0NGbsflQxSo5o//GUJIHANTg+AMYqACSBPLiECx";

    # Users on this machine. Each one needs configurations/home/<name>.nix

    users.upwrd = {
      admin = true;
      extraGroups = [
        "samba"
        "media"
      ];
      shell = "zsh";
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8F0zWwhg4pmbR7m9NuiJIttD00J9QiSxJ8ps0/0W7u upwrd@fox"
      ];
    };

    # Feature switches
    desktop.enable = false; # niri + Noctalia + graphical login screen
    gaming.enable = false; # Steam
    server.enable = true; # watchdog, no sleep, GC, SMART

    # Services, defined in /modules/nixos/services/
    services = {
      tailscale.enable = true;
      pihole.enable = true;
      llama = {
        enable = true;
        models = {

          "LFM3-Omni-2B" = hf "LiquidAI/LFM3-Omni-2B-GGUF" "LFM3-Omni-2B-Q4_K_M.gguf";

          "Phi-4-mini-instruct" = hf "unsloth/Phi-4-mini-instruct-GGUF" "Phi-4-mini-instruct-Q4_K_M.gguf";

          "Qwen3.5-9B-Heretic" =
            hf "mradermacher/DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic-GGUF" "DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic.Q4_K_M.gguf";

          "Nemotron-3.5-Bolt-E4B" =
            hf "nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB" "Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf";

          "Qwen3.5-4B" = hf "unsloth/Qwen3.5-4B-GGUF" "Qwen3.5-4B-Q4_K_M.gguf";

        };
      };
      samba = {
        enable = true;
        shares = {
          media = {
            path = "/srv/nas/media";
            users = inGroup "samba";
          };
          mac-files = {
            path = "/srv/nas/mac";
            users = inGroup "samba";
          };
        };
      };
      navidrome.enable = true;

      beszel_hub.enable = true;
      beszel_agent.enable = true;

      signal_cli.enable = true;
    };

    # Every service above that has a web UI gets <name>.home.intejer.dev through Caddy.
    proxy = {
      enable = true;
      domain = "home.intejer.dev";

      # Found via tailscale ip -4
      address = "100.92.245.95";
      acme.dns = ''
        porkbun {
          api_key {env.PORKBUN_API_KEY}
          api_secret_key {env.PORKBUN_API_SECRET_KEY}
        }
      '';
    };
  };
}
