# Fastmail to iCloud sync on Cobra

The service is enabled in Cobra's configuration in **dry-run mode**, with
user-supplied encrypted credentials and the shared `github-pat.age` for GHCR
authentication. These configuration changes still require deployment. It uses
`ghcr.io/chadwagoner/fastmail-icloud-sync:2026.12.1`, runs as the image's
non-root UID 10001, and publishes no ports.

## Create the secrets yourself

Create a Fastmail app password with calendar access and an Apple app-specific
password (requires Apple Account two-factor authentication). Do not use your
main account passwords or send credentials in chat.

From this repository's root, run:

```console
EDITOR=vim make agenix-edit AGE_FILE=cobra-fastmail-icloud-sync-env.age
```

Enter environment-file assignments with your actual values:

```dotenv
FASTMAIL_USERNAME=you@fastmail.com
FASTMAIL_APP_PASSWORD=replace-with-fastmail-app-password
ICLOUD_USERNAME=you@icloud.com
ICLOUD_APP_PASSWORD=replace-with-apple-app-specific-password
ICLOUD_CALENDAR=Exact writable iCloud calendar name
CALENDAR_NAMES=Exact Fastmail work calendar name
SYNC_TITLE=Chad - Work
SYNC_TIMEZONE=America/Indiana/Indianapolis
SYNC_ID=chad-work
SYNC_INTERVAL_SECONDS=86400
PAST_DAYS=30
FUTURE_DAYS=365
MAX_DELETIONS=25
```

The first five variables are required. The remaining settings are optional;
review source selection before enabling writes. Unset or blank `CALENDAR_NAMES`
selects **all** Fastmail calendars. Use a disposable destination calendar for
initial validation. Keep `SYNC_ID` stable and unique for this sync.
Optional `FASTMAIL_EMAILS` lists aliases used to detect declined invitations.
Do not set `DATABASE_PATH` or `DRY_RUN` here: the service manages these, and
also forces `--dry-run` while its `dryRun` option is true.

Agenix encrypts the file for the administrator and Cobra; only ciphertext
belongs in Git. The runtime file is root-readable at
`/run/agenix/cobra-fastmail-icloud-sync-env`. Do not commit plaintext, put
credentials in Nix strings, or pass them as command-line arguments.

### Private GHCR package only

Package visibility has not been confirmed. Cobra is configured to reuse the
shared `github-pat.age` token, which needs `read:packages` and access to the
package. Cobra is listed as a recipient in the rules. If changing recipients
again, re-encrypt the existing ciphertext to grant access:

```console
make agenix-rekey AGE_FILE=github-pat.age
```

This preserves the token and updates its encryption recipients. The following
configuration is already present in `hosts/cobra/services.nix`:

```nix
age.secrets.github-pat = {
  file = ../../secrets/github-pat.age;
  owner = "root";
  group = "root";
  mode = "0400";
};
fleet.service.fastmail-icloud-sync.registryPasswordFile =
  "/run/agenix/github-pat";
```

The configured registry username is `chadwagoner`. Changing recipient rules
alone does not grant access: commit the rekeyed ciphertext too.
Podman's generated registry authentication is sensitive host state.
If switching to anonymous pulls for a public package, remove the service's
`registryPasswordFile` setting; remove the host's PAT declaration only if no
other Cobra service uses it.

## Enable and verify

Stop any existing local scheduler for this destination and `SYNC_ID` first.
Run only one instance; do not discard an existing production database or change
its sync identity casually.

The environment ciphertext has been supplied and
`fleet.service.fastmail-icloud-sync.enable = true` is configured in Cobra's
service selection. Keep `dryRun = true`. Stage the new module and encrypted files
in Git before evaluating a Git-backed flake:

```console
make nix-check
make nix-eval HOST=cobra
```

Commit and push, then follow the [deployment workflow](../../README.md#commands)
using `REMOTE_FLAKE=github:chadwagoner/GARAGELAB.fleet/<branch>` for an unmerged
branch. No deployment or live calendar access is performed by these checks.

After activation:

```console
ssh cobra systemctl status podman-fastmail-icloud-sync.service --no-pager
ssh cobra sudo journalctl -u podman-fastmail-icloud-sync.service -n 100 --no-pager
ssh cobra sudo podman exec fastmail-icloud-sync test -w /data
```

There is no HTTP endpoint or image healthcheck. Confirm a successful dry-run,
provider authentication, exact calendar selection, and expected counts in logs.
The loop runs immediately on startup, then daily by default.

After reviewing the preview, set
`fleet.service.fastmail-icloud-sync.dryRun = false` and redeploy to permit
**iCloud creates, updates, and deletions**. Fastmail remains read-only.
Source/window changes can remove managed blocks; an empty successful source
read can remove all owned blocks, subject to the deletion guard.

## State, backups, and updates

`fastmail-icloud-sync.data` mounts at `/data` and contains private SQLite state
and its lock file. Podman should initialize a new named volume from the image's
owned `/data`; verify writability rather than making it world-writable.
Cobra's [volume backup job](container-volume-backups.md) automatically discovers
the volume when enabled, stops the service for a consistent export, and
restarts it afterward. Each restart triggers an immediate sync/preview.
Restore with the service stopped and preserve `SYNC_ID` and destination.

Renovate detects the versioned image declaration. Private registry lookup may
require separate Renovate credentials; a host-side pull token does not grant
Renovate access. Until configured, update private image versions manually.
To stop syncing, disable the service and redeploy; retained state and existing
iCloud blocks are not deleted.
