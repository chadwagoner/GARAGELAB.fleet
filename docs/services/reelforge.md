# Forge on Cobra

The dashboard is named Forge. The `reelforge` service name, URL, image path
and storage identifiers are unchanged.

## v1.0 production handoff (not Cobra)

Do not copy the pilot module unchanged to a different production host.

- [ ] Use `docktail.service.name = "forge"`, container `forge`, systemd unit
  `podman-forge.service`, volume `forge-config` and `/var/lib/forge-scratch`.
- [ ] Verify the private `ghcr.io/chadwagoner/forge` package and pin a tested
  digest before changing the image path. Keep the old pin for rollback.
- [ ] Use separate local state. If migrating, stop writers, back up first and
  verify the restored inventory and scratch records before resuming dispatch.
- [ ] Check private HTTPS and authentication, read-only TV, QSV, backup coverage,
  monitoring and dashboard links. Record the host, URL, revision, digest,
  verification date and rollback procedure in the deployment record.

## Pilot configuration

This service inventories TV and can encode manually selected episodes to local
scratch. It uses the existing GHCR
read credential, proxy network and Docktail HTTPS service `reelforge`.
No host port is published. Only the TV subdirectory of the configured media
export is bound, read-only. The service checks that export before startup.
The Intel render device supports diagnostics and up to two QSV workers.
The default is one. Check playback headroom before changing this persisted
setting. Only authenticated users can preview and queue jobs.

Local `/var/lib/reelforge-scratch` maps to `/scratch`. It is not a named
volume or part of the container-volume backup. Monitor free space and inspect
retained job directories manually. Scratch is not a backup. Authenticated users
can compare private clips and stills, record decisions and explicitly delete a
rejected scratch copy. Approval does not replace media. Before maintenance,
pause dispatch and let encodes and review checks finish. On restart, pending
encodes wait for manual resume and interrupted checks need to be run again.

Sign in as `admin` and choose **Scan library**. Obtain the generated password
privately from the host; do not paste it into a ticket or CI log:

```sh
ssh cobra 'sudo podman exec reelforge cat /config/password'
```

The `reelforge-config` volume contains the password and local SQLite inventory.
It is included in the fleet's named-volume backups. Stop the service before
restoring it. Neither the scan nor a restore of that volume should modify media.

```sh
ssh cobra 'systemctl is-active podman-reelforge; sudo podman logs --tail 20 reelforge'
ssh cobra 'sudo podman inspect reelforge --format "{{range .Mounts}}{{.Destination}} RW={{.RW}} {{end}}"'
```

Expect `/media/tv RW=false`, `/scratch RW=true` and `/config RW=true`. Unavailable or empty
libraries do not replace the last good inventory. For rollback, revert the
service import and redeploy, keeping the named volume for future use.
