{ config, lib, ... }:

{
  virtualisation.oci-containers.containers.maintainerr = {
    image = "ghcr.io/maintainerr/maintainerr:3.34.0@sha256:89dc965ed21a531b30580219ba3b9903bcc201427f8abf2efc5ff2b2ffec4e2f";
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
