{ lib, ... }:

{
  virtualisation.oci-containers.containers.apprise = {
    image = "docker.io/caronc/apprise:2.4.0@sha256:f45f635d939ec647b5f99a410020ee8fc17eea122290137072d3b5825af0703f";
    environment = {
      APPRISE_STATEFUL_MODE = "simple";
      APPRISE_WORKER_COUNT = "4";
    };
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "apprise";
      "docktail.service.port" = "8000";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [ "apprise.config:/config" ];
  };

  systemd.services.podman-apprise.serviceConfig.Restart =
    lib.mkForce "always";
}
