{
  config,
  flake,
  lib,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  token = config.sops.secrets."services/beszel/token".path;

in
mkService config
  {
    name = "beszel_agent";
    description = "Beszel data collection";
    imports = [ flake.inputs.sops-nix.nixosModules.sops ];
  }
  (port: {

    sops.secrets."services/beszel/token" = { };

    # The agent reads container stats from Podman's Docker-compatible socket.
    virtualisation.podman.enable = true;

    services.beszel.agent = {
      enable = true;
      environment = {
        LISTEN = toString port;
        HUB_URL = "https://beszel.${config.me.proxy.domain}";
        KEY = config.me.pubkeys.ssh;
        TOKEN_FILE = token;
        DOCKER_HOST = "unix:///run/podman/podman.sock";
      };

      smartmon.enable = true;

    };

    systemd.services.beszel-agent.serviceConfig.SupplementaryGroups = [ "podman" ];


  })
