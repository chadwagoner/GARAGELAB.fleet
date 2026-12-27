# ReelForge on Cobra

This is a read-only TV inventory, not a transcoder. It uses the existing GHCR
read credential, proxy network and Docktail HTTPS service `reelforge`.
No host port is published. Only the TV subdirectory of the configured media
export is bound, read-only. The service checks that export before startup.
The Intel render device is for initialization diagnostics, not encoding.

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

Expect `/media/tv RW=false` and `/config RW=true`. Unavailable or empty
libraries do not replace the last good inventory. For rollback, revert the
service import and redeploy, keeping the named volume for future use.
