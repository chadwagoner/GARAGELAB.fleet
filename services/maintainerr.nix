{ config, lib, ... }:

{
  virtualisation.oci-containers.containers.maintainerr = {
    image = "ghcr.io/maintainerr/maintainerr:3.36.0@sha256:ed961c3beeaffe85a5863f18deee58a73ab9877041f6724770aca10efe054b56";
    environment = {
      TZ = config.time.timeZone;
      TELEMETRY = "off";
    };
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "maintainerr";
      "docktail.service.port" = "6246";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    # The upstream image runs as UID/GID 1000 and requires writable data.
    volumes = [ "maintainerr.data:/opt/data:U" ];
  };

  systemd.services.podman-maintainerr.serviceConfig.Restart =
    lib.mkForce "always";
}
