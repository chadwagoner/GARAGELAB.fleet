{ config, lib, ... }:

{
  virtualisation.oci-containers.containers.tracearr = {
    image = "ghcr.io/connorgallopo/tracearr:supervised-3.4.0@sha256:e9dd7b0c336fb4c3a159b7e89304aba23690d2d8906fb0c591513fe03ebc0743";
    environment = {
      TZ = config.time.timeZone;
      LOG_LEVEL = "info";
      TRUST_PROXY = "true";
    };
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "tracearr";
      "docktail.service.port" = "3000";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [
      "tracearr.postgres:/data/postgres"
      "tracearr.redis:/data/redis"
      "tracearr.data:/data/tracearr"
      "tracearr.backups:/data/backup"
    ];
    extraOptions = [
      "--memory=3g"
      "--shm-size=512m"
      "--ulimit=nofile=65536:65536"
    ];
  };

  systemd.services.podman-tracearr.serviceConfig.Restart = lib.mkForce "always";
}
