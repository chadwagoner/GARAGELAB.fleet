# Satisfactory dedicated server

Cobra imports [`services/satisfactory-server.nix`](../../services/satisfactory-server.nix)
and runs the [wolveix image](https://hub.docker.com/r/wolveix/satisfactory-server)
with Podman. The existing versioned image is pinned by digest.

## Access and first startup

- Game/API port: TCP and UDP 7777.
- Reliable messaging port: TCP 8888.
- Published ports bind on all host interfaces, not just localhost.
  Podman-published ports bypass the NixOS firewall; restrict access at the
  network boundary as needed. No router port forwarding is configured here.
- Memory limit: 8 GiB, with a 2 GiB soft reservation. Leave sufficient RAM for
  Cobra's other workloads.

The first start downloads the dedicated server through SteamCMD and can take
several minutes. In Satisfactory's **Server Manager**, add `192.168.128.3` on
port `7777` (or Cobra's reachable Tailscale address). Claim the server and set
the administrator and player passwords there before exposing it to untrusted
networks. Do not commit passwords to the module.

## Deploy and verify

Commit and push the change, then follow the repository's
[deployment workflow](../../README.md#commands). For a feature branch, set
`REMOTE_FLAKE=github:chadwagoner/GARAGELAB.fleet/<branch>` on deployment commands;
the default uses the remote default branch, not your working tree.

After activation:

```console
ssh cobra systemctl status podman-satisfactory-server.service --no-pager
ssh cobra sudo podman logs --tail 100 satisfactory-server
ssh cobra sudo podman healthcheck run satisfactory-server
```

Confirm the game client can connect, claim the server, and load a session.
Nix evaluation alone does not establish runtime health or network reachability.

## Persistence, backups, and updates

The named volume `satisfactory-server.config` mounts at `/config` and keeps the
server configuration and saves. Preserve it across upgrades.

Cobra's [container-volume backup job](container-volume-backups.md) automatically
discovers this volume now that the service is imported. It stops the server,
exports the volume, then restarts it, causing brief gameplay downtime. Restore
with the server stopped using the linked runbook.

Renovate manages the container image pin. The image also updates the game
server through SteamCMD at startup by default, so an unchanged image digest
does not freeze the game version. Review upstream release notes and preserve
saves before upgrades.
