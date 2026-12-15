# Caddy reverse proxy that serves each service at its own subdomain, for example
# pihole.home.arpa. Switched on with `me.proxy.enable = true;`
#
# Service modules register themselves in `me.proxy.services`, so enabling a service is all
# it takes to get its subdomain. Backends listen on 127.0.0.1 only. The one thing this
# module opens in the firewall is 80 and 443 for Caddy itself.
#
# Names resolve through Pi-hole. When `me.proxy.address` is set, a wildcard record sends
# every subdomain of `me.proxy.domain` to that address, so new services need no DNS work.
{
  config,
  lib,
  flake,
  pkgs,
  ...
}:
let
  cfg = config.me.proxy;

  tlsConfig =
    if cfg.acme.dns != null then
      ''
        tls {
          dns ${cfg.acme.dns}
          resolvers 1.1.1.1 9.9.9.9
          propagation_timeout 10m
        }
      ''
    else
      "tls internal";

  routes = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: port: ''
      @${name} host ${name}.${cfg.domain}
      handle @${name} {
        ${cfg.extraConfig.${name} or ""}
        reverse_proxy 127.0.0.1:${toString port} {
          ${cfg.upstreamConfig.${name} or ""}
        }
      }
    '') cfg.services
  );

in
{
  options.me.proxy = {
    enable = lib.mkEnableOption "Caddy reverse proxy with one subdomain per service";

    domain = lib.mkOption {
      type = lib.types.str;
      example = "home.arpa";
      description = "Base domain. Each service is served at <name>.<domain>";
    };

    address = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "192.168.1.50";
      description = "Address of this machine. When set and Pi-hole is on, every subdomain resolves to it";
    };

    services = lib.mkOption {
      type = lib.types.attrsOf lib.types.port;
      default = { };
      example = {
        pihole = 8080;
      };
      description = "Subdomain name mapped to the local port of the service. Filled in by the service modules";
    };

    acme.dns = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Body of the Caddy `tls {dns ...}` directive. Null fallsback to `tls internal`";
    };

    extraConfig = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      description = "Extra Caddy directives for one service, like auth";
    };

    upstreamConfig = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      description = "Extra directives inside one service's reverse_proxy block";
    };

  };

  imports = [ flake.inputs.sops-nix.nixosModules.sops ];

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.me.services.tailscale.enable;
        message = "me.proxy relies on Tailscale for access. Enable me.services.tailscale.";
      }

      {
        assertion =
          let
            ports = lib.attrValues config.me.ports;
          in
          lib.length ports == lib.length (lib.unique ports);
        message = "Two services in me.ports share the same port number.";
      }
    ];
    services = {
      caddy = {
        package = pkgs.caddy.withPlugins {
          plugins = [ "github.com/caddy-dns/porkbun@v0.3.1" ];
          hash = "sha256-YwOZ6e/k4kHk1b88MOejEr0Oa610ogeGPZc0QJxfek8";
        };

        enable = true;
        virtualHosts."*.${cfg.domain}".extraConfig = ''
          ${tlsConfig}
          ${routes}
          handle {
            abort
          }
        '';

        environmentFile = lib.mkIf (cfg.acme.dns != null) config.sops.secrets."caddy/env".path;
      };

      # If I ever get my own router, then this can open for LAN access.
      # On shared wifi this is very dangerous.
      #
      # # Caddy itself must be reachable. Everything behind it stays closed.
      # networking.firewall.allowedTCPPorts = [
      #   80
      #   443
      # ];

      # Wildcard record. dnsmasq matches the domain and everything below it.
      pihole-ftl.settings.misc.dnsmasq_lines = lib.mkIf (
        cfg.address != null && config.services.pihole-ftl.enable
      ) [ "address=/${cfg.domain}/${cfg.address}" ];
    };

    sops.secrets."caddy/env".restartUnits = [ "caddy.service" ];
  };
}
