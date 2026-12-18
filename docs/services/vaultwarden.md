# Configure and operate Vaultwarden

[`vaultwarden.nix`](../../services/vaultwarden.nix) runs the official
[Vaultwarden](https://github.com/dani-garcia/vaultwarden) image on Cobra.
Docktail exposes the `vault` service at:

```text
https://vault.unicorn-stargazer.ts.net
```

The URL follows `fleet.tailscale.magicDnsSuffix`. No container ports are
published on the host; access is through Docktail on the tailnet, subject to
your tailnet access policy. Configure Bitwarden clients with this HTTPS URL
as their self-hosted server.

Public signups are disabled. The token-protected `/admin` page manages account
invitations. SMTP is not configured, so invitations and other account emails
are not sent.

## Create the admin secret before deploying

Choose a strong, unique admin token and retain it securely outside this
Vaultwarden installation. Generate its Argon2 PHC hash interactively with the
same pinned image as the service:

```console
image=$(sed -n 's/.*image = "\(.*\)";/\1/p' services/vaultwarden.nix)
ssh -t cobra sudo podman run --rm -it "$image" /vaultwarden hash
```

Enter the token at the prompts, not as a command-line argument. Then create
the Agenix secret on your trusted workstation:

```console
EDITOR=vim make agenix-edit AGE_FILE=vaultwarden-env.age
```

The encrypted payload must contain one line, replacing the placeholder with
the complete generated PHC hash:

```text
ADMIN_TOKEN=$argon2id$...
```

Use the actual hash, not the ellipsis. Do not add quotes or double the dollar
signs: this is a Podman environment file, not Docker Compose. Never put the
plaintext token or environment file in Git or chat. Follow the
[Agenix runbook](../secrets.md) for editor hygiene and recovery identities.
Only the encrypted `secrets/vaultwarden-env.age` belongs in Git.

Agenix decrypts the file to `/run/agenix/vaultwarden-env`; Podman reads it at
container startup. The secret is required: configuration validation and
deployment must not proceed with a missing file or a placeholder token.

## Validate and deploy

Once the encrypted secret exists, include the new files in the Git-based
flake source and validate:

```console
git add services/vaultwarden.nix secrets/vaultwarden-env.age
make nix-check
make nix-eval HOST=cobra
```

Review the changes, commit and push, then use the normal remote build/test
workflow. Remote commands default to the repository's default branch; set
`REMOTE_FLAKE` explicitly when testing a feature branch.

After deployment:

```console
ssh cobra sudo systemctl status podman-vaultwarden.service podman-docktail.service --no-pager
make remote-container-logs HOST=cobra CONTAINER=vaultwarden
ssh cobra sudo test -s /run/agenix/vaultwarden-env
```

From a tailnet device:

1. Open the HTTPS URL and verify that the web vault loads without certificate
   errors.
2. Open `/admin` and authenticate with the original admin token, not its hash.
3. Invite your first account's email address.
4. Open `https://vault.unicorn-stargazer.ts.net/#/signup` and register using
   exactly that invited email address. Without SMTP, this manual process
   replaces an invitation email.
5. Confirm that an uninvited email cannot register.
6. Connect a Bitwarden client using the self-hosted URL and verify vault sync.
   Check that `/notifications/hub` can upgrade to a WebSocket through Docktail
   when testing live update notifications.

Admin-page settings can persist in `/data/config.json` and override environment
settings. Avoid changing environment-managed settings through the admin UI;
review overrides if registration or domain behavior differs from the module.

## Backups and recovery

The named Podman volume `vaultwarden.data` holds `/data`, including the SQLite
database, attachments, and application keys. The existing
[container-volume backup](container-volume-backups.md) discovers it
automatically and stops Vaultwarden during export for a consistent backup.
Expect a brief outage during that volume's backup.

Before relying on this password vault, run a backup and test a restore:

```console
make remote-backup HOST=cobra
make remote-backup-list HOST=cobra VOLUME=vaultwarden.data
```

Follow the backup runbook's restore test in an isolated environment; do not
overwrite the live vault as a test. Retain the Agenix recovery identity,
encrypted admin environment file, and Restic recovery credentials separately
from the vault. Do not delete the data volume to troubleshoot startup.

Changing the admin token does not recover a forgotten user's master password.
Without SMTP, email-based features are unavailable; configure SMTP separately
if those features are needed later.
