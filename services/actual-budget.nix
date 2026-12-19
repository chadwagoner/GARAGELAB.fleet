{ lib, ... }:

{
  virtualisation.oci-containers.containers.actual-budget = {
    image = "docker.io/actualbudget/actual-server:26.12.0@sha256:8d54b6672b0f006b24280899baa16feb84f68b4e79b14040aaaed4227ebe3316";
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "actual";
      "docktail.service.port" = "5006";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [ "actual-budget.data:/data" ];
  };

  systemd.services.podman-actual-budget.serviceConfig.Restart =
    lib.mkForce "always";
}
