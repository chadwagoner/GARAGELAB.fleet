# Container services

Declare each Podman workload in its own NixOS module in the repository's
[`services/`](../../services/) directory, then add that module to the
appropriate `hosts/<host>/services.nix`. Name the module after the service,
for example `services/adguard.nix`. Keeping the import explicit makes the
deployment change visible in review.

Use the NixOS `virtualisation.oci-containers.containers` module rather than a
separate Compose file. NixOS creates a `podman-<name>.service` systemd unit,
sends logs to journald, and starts the container at boot by default.

## Service guides

- [LAN-first DNS, reverse proxy, and authentication proposal](local-ingress-proposal.md)
- [Apprise API and Signal CLI REST API](apprise-signal.md)
- [Beszel](beszel.md)
- [Container-volume backups](container-volume-backups.md)
- [Fastmail to iCloud sync](fastmail-icloud-sync.md)
- [Fastmail Meeting Nudger](fastmail-meeting-nudger.md)
- [Pocket ID](pocket-id.md)
- [ReelForge TV inventory](reelforge.md)
- [Satisfactory dedicated server](satisfactory-server.md)
- [Tracearr](tracearr.md)
- [Vaultwarden](vaultwarden.md)
- [Home Assistant Zigbee2MQTT](zigbee2mqtt.md)

## Service skeleton

```nix
{ ... }:

{
  virtualisation.oci-containers.containers.example = {
    image = "ghcr.io/example/example:1.2.3";
    ports = [ "127.0.0.1:8080:8080" ];
    volumes = [ "/var/lib/example:/data" ];
  };
}
```

Use a versioned tag instead of `latest`. Renovate matches `image = "...";`
declarations in `services/*.nix`, pins the selected image to an immutable
digest, and opens weekly PRs for tag or digest changes. Merging the PR updates
the declarative image used at the next NixOS switch.

## Operational guidance

- Bind published ports to `127.0.0.1` unless the service must be reachable
  directly from the network. Podman-published ports bypass the NixOS firewall.
- Store persistent state in an explicit host directory or named volume and
  include its backup policy with the service.
- Put secrets in a managed runtime file and reference it with
  `environmentFiles` or the service's supported file-based secret option; do
  not commit secret values in `environment`.
- Prefer a dedicated rootless Podman user when the workload supports it.
  Rootful containers should be reserved for services that need host devices,
  privileged ports, or similar access.
- Review image release notes and let the NixOS CI build pass before merging a
  Renovate PR. Container image updates are intentionally not automerged.
