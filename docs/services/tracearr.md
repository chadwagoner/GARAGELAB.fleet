# Tracearr

Cobra runs Tracearr's supervised image: one container includes the application,
TimescaleDB/PostgreSQL, and Redis. No separate database containers are needed.
Upstream's [supervised deployment example](https://github.com/connorgallopo/Tracearr/blob/v3.3.0/docker/examples/docker-compose.supervised-example.yml)
targets bare-metal hosts, not VMs or nested container hosts.

## Configuration

- Module: [`services/tracearr.nix`](../../services/tracearr.nix), explicitly
  imported by Cobra.
- Image: `ghcr.io/connorgallopo/tracearr:supervised-3.3.0`, pinned by digest.
- Access: `https://tracearr.<MagicDNS suffix>` through Docktail/Tailscale.
  Docktail connects to HTTP port 3000 on the `proxy` network; no host ports
  are published.
- `TRUST_PROXY=true` trusts the one reverse-proxy hop.
- Upstream resource settings: 3 GiB memory limit, 512 MiB shared memory, and
  a soft/hard open-file limit of 65536. The memory limit is a ceiling, not a
  reservation; leave enough host RAM available for the embedded database.

Upstream generates secrets on first startup. Keep the persistent data; do not
replace the volumes when updating the image or commit generated secrets.
Configure Plex/Jellyfin/Emby connections and credentials in Tracearr's UI.

## Deployment and verification

Commit and push the configuration, then use the normal Cobra deployment:

```console
make remote-build HOST=cobra
make remote-dry-activate HOST=cobra
make remote-test HOST=cobra
make remote-activation-status HOST=cobra
```

Verify the activation succeeded before clearing it and doing a persistent
`remote-switch`; see the [deployment workflow](../../README.md#commands).
On first startup, allow time for database initialization and migrations.

```console
ssh cobra sudo podman logs --tail 100 tracearr
ssh cobra sudo podman exec tracearr curl -fsS http://127.0.0.1:3000/health
```

Open the HTTPS address, complete the initial administrator setup, and connect
your media server. Do not consider evaluation/build checks proof that the
application or media-server integration is healthy.

## Persistent state and backups

| Named volume | Container path | Purpose |
| --- | --- | --- |
| `tracearr.postgres` | `/data/postgres` | TimescaleDB/PostgreSQL database |
| `tracearr.redis` | `/data/redis` | Redis state |
| `tracearr.data` | `/data/tracearr` | Application state and generated secrets |
| `tracearr.backups` | `/data/backup` | Application backup files |

Cobra's [container-volume backups](container-volume-backups.md) automatically
discover these named volumes. The backup job stops Tracearr once, exports all
four volumes, then starts it again. This causes temporary downtime but avoids
backing up live database files inconsistently.

Restore the four volumes from the same backup run with Tracearr stopped; follow
the existing volume-restore runbook. Keep the corresponding image version for
recovery rather than assuming database migrations can be rolled back.

## Updates

The Renovate rule recognizes only `supervised-X.Y.Z` tags, so an update cannot
silently select the image that requires external databases. Existing weekly
scheduling, seven-day release age, manual merge policy, and exclusion of `.0`
releases still apply. Review upstream migration notes before updating.
