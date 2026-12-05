{ lib, ... }:

{
  virtualisation.oci-containers.containers.signal-api = {
    image = "docker.io/bbernhard/signal-cli-rest-api:0.102@sha256:6b35b3527459aec9c459398de33f4f229239b3f17b0989d4bceb5191ad71fca9";
    environment = {
      MODE = "native";
    };
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "signal-api";
      "docktail.service.port" = "8080";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [ "signal-api.data:/home/.local/share/signal-cli" ];
  };

  systemd.services.podman-signal-api.serviceConfig.Restart =
    lib.mkForce "always";
}
