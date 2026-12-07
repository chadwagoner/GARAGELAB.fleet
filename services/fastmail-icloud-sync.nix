{ config, lib, ... }:

let
  cfg = config.fleet.service.fastmail-icloud-sync;
in
{
  options.fleet.service.fastmail-icloud-sync = {
    enable = lib.mkEnableOption "the Fastmail to iCloud busy-block sync";

    dryRun = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Preview changes without writing to iCloud.";
    };

    registryPasswordFile = lib.mkOption {
      type = lib.types.nullOr (lib.types.strMatching "^/.*");
      default = null;
      description = "Optional runtime file containing a GHCR read:packages token.";
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets.cobra-fastmail-icloud-sync-env = {
      file = ../secrets/cobra-fastmail-icloud-sync-env.age;
      owner = "root";
      group = "root";
      mode = "0400";
    };

    virtualisation.oci-containers.containers.fastmail-icloud-sync = {
      image = "ghcr.io/chadwagoner/fastmail-icloud-sync:2026.12.4";
      login = lib.mkIf (cfg.registryPasswordFile != null) {
        registry = "ghcr.io";
        username = "chadwagoner";
        passwordFile = cfg.registryPasswordFile;
      };
      environmentFiles = [
        config.age.secrets.cobra-fastmail-icloud-sync-env.path
      ];
      environment = {
        DATABASE_PATH = "/data/sync.sqlite3";
        DRY_RUN = lib.boolToString cfg.dryRun;
        SCHEDULE_TIME = "08:00";
        TZ = "America/Indiana/Indianapolis";
      };
      cmd = [ "--loop" ] ++ lib.optional cfg.dryRun "--dry-run";
      volumes = [ "fastmail-icloud-sync.data:/data" ];
      extraOptions = [
        "--read-only"
        "--tmpfs=/tmp:rw,nosuid,nodev"
        "--security-opt=no-new-privileges"
        "--cap-drop=ALL"
      ];
    };

    # Match upstream's 90-second grace period, including the Podman stop call.
    systemd.services.podman-fastmail-icloud-sync.preStop = lib.mkBefore ''
      ${lib.getExe config.virtualisation.podman.package} stop --ignore --time=90 fastmail-icloud-sync
    '';
    systemd.services.podman-fastmail-icloud-sync.serviceConfig.TimeoutStopSec =
      lib.mkForce "120s";
  };
}
