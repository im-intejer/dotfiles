# dotfiles

One flake for every Nix machine I control. It is built on [nixos-unified](https://nixos-unified.org), which wires each file under `configurations/` and `modules/` into a flake output automatically.

## Machines

Hostnames are mammals that reflect each machine's size and personality.

| Host | Hardware | Role |
| --- | --- | --- |
| `fox` | 2017 MacBook Air | NixOS laptop with niri, Noctalia and Steam |
| `coyote` | HP EliteDesk 800 G4 | Headless home server (Pi-hole, llama.cpp, Navidrome, Samba) |
| `macbook` | Mac | nix-darwin plus the shared Home Manager setup |

## Layout

```
flake.nix                      inputs only
configurations/
  nixos/<host>/                one folder per NixOS machine
  darwin/<host>.nix            one file per Mac
  home/<user>.nix              one file per user, shared by every machine
modules/
  common/                      shared by NixOS and nix-darwin (users, nix settings)
  nixos/                       reusable NixOS modules
    desktop.nix                niri, Noctalia and the greetd login screen
    gaming.nix                 Steam, gamemode, gamescope
    server.nix                 headless self-recovery defaults
    services/                  one module per service, plus the reverse proxy
  darwin/                      reusable nix-darwin modules
  home/                        Home Manager modules, all loaded automatically
```

Host folders hold only what is specific to one machine. Anything reusable lives in `modules/` behind an enable switch, so a host file reads as a list of switches.

## Switches

| Switch | Effect |
| --- | --- |
| `me.desktop.enable` | niri, Noctalia and a graphical login screen |
| `me.gaming.enable` | Steam, gamemode and gamescope |
| `me.server.enable` | watchdog, no sleep, disk hygiene, SMART monitoring |
| `me.services.<name>.enable` | one service from `modules/nixos/services/` |
| `me.proxy.enable` | Caddy reverse proxy serving each service at `<name>.<domain>` |

## Services and the reverse proxy

Web services listen on `127.0.0.1` only and register themselves in `me.proxy.services`. Caddy is the single way in, and it is the only web port in the firewall (80 and 443). Enabling a service gives it a subdomain with no other work.

Some things cannot go through an HTTP proxy and keep their own firewall rules. These are DNS for Pi-hole (port 53), SMB for Samba and SSH.

To add a service, create `modules/nixos/services/<name>.nix` with an `enable` option, bind it to `127.0.0.1`, set `me.proxy.services.<name> = <port>;` and add the file to `services/default.nix`. Then switch it on in the host file.

### DNS

Pi-hole answers every name under `me.proxy.domain` with `me.proxy.address` through one wildcard record. Each client has to use coyote as its DNS server. Set that in the router's DHCP settings, or per device. Tailscale runs with `--accept-dns=false`, so tailnet devices need a manual resolver setting.

### HTTPS

Caddy issues certificates from its own CA (`tls internal`), so each client trusts the root once. It is at `/var/lib/caddy/.local/share/caddy/pki/authorities/local/root.crt` on coyote.

## Using it

Run everything from a checkout of this repo. `just` lists the shortcuts.

```sh
just run                 # apply to this machine
just deploy-test coyote  # build here, test on a remote host without changing the boot default
just deploy coyote       # build here and switch a remote host
just home                # Home Manager only, for any other OS
just update              # refresh flake.lock
```

A new NixOS machine is a copy of an existing folder under `configurations/nixos/`. Name it after the hostname and replace `hardware-configuration.nix` with the output of `nixos-generate-config`.

## Secrets

Secrets use sops-nix with an age key. The rules are in `.sops.yaml` and the encrypted file for coyote is `configurations/nixos/coyote/secrets/secrets.yaml`.

## Tips from experience

Sometimes a file in the home directory has to be deleted before a rebuild takes effect. `~/.bashrc` is a common culprit.
