# Fleet improvement backlog

From the 2026-12-19 repository review. These are proposals, not approved
operational changes. Start with the first two groups; each group could be a PR.

## 1. Repository hygiene and CI

- [ ] Protect decrypted backup downloads: ignore archives and partial files,
  set `umask 077` in `make remote-backup-download`, and prefer destinations
  outside the checkout.
- [ ] Make `git-cleanup` skip unmerged branches by default instead of using
  `git branch -D` whenever the upstream disappears.
- [ ] Run both `scripts/test-remote-activation*.py` suites in
  `.github/workflows/nixos.yml`. All 16 tests passed locally during review.
- [ ] Correct the Cobra backup runbook: `hosts/cobra/configuration.nix`
  schedules Sunday 10:00 UTC, not 09:30 UTC.

## 2. Deployment safety

- [ ] Use the same pushed Git revision for remote build, dry activation, test,
  and switch. Record `system.configurationRevision` and verify it after activation.
- [ ] Stagger automatic upgrades instead of giving all hosts the same Sunday
  window. Consider `edge-1217` first, then `edge-6201`, then `cobra`. Decide
  what health checks must pass before rolling forward.
- [ ] Ensure Cobra has a recent successful backup before upgrading. Avoid
  overlapping backups with upgrades or reboots.

## 3. Operational alerts

- [ ] Reuse Apprise, Signal, and Beszel where practical for failed upgrades,
  backup or maintenance failures, stale snapshots, container restart loops,
  unavailable NFS mounts, low disk space, and pending reboots.
- [ ] Monitor Cobra from outside the host so a complete outage can trigger an alert.

## 4. Disaster recovery

- [ ] Set acceptable data-loss windows by service. Consider six-hourly
  Vaultwarden backups and daily Actual Budget backups. Evaluate application-aware
  backups before increasing how often containers stop.
- [ ] Define backup coverage for stateful services on `edge-6201`, which
  doesn't import the container backup module.
- [ ] Verify whether an independent off-site or immutable copy exists and
  arrange one if needed.
- [ ] Supplement the existing CI fixture restore with periodic isolated restores
  from real snapshots. Verify application startup and document bare-metal
  recovery for each host.

## 5. Maintainability and checks

- [ ] Reduce repetition in `flake.nix` with a small `mkHost` helper while
  keeping per-host service imports explicit.
- [ ] Add fleet-wide Make targets for evaluation, status, deployed revisions,
  and reboot requirements.
- [ ] Run the backup integration test in parallel with host builds. Consider
  `nixfmt`, `statix`, `deadnix`, ShellCheck, Gitleaks, and Renovate validation.
- [ ] Automate key checks from `docs/services/README.md`: image digests,
  backup coverage or exclusions, secret handling, port conflicts, and
  documented exceptions for privileged containers and host networking.
