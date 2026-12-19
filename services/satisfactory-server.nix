{ lib, ... }:

{
  virtualisation.oci-containers.containers.satisfactory-server = {
    image = "docker.io/wolveix/satisfactory-server:v1.10.0@sha256:ca895e72c78a586c4b9f50774a852f53915dc7299977af5ba26978607fad9213";
    extraOptions = [
      "--memory=8g"
      "--memory-reservation=2g"
    ];
    hostname = "satisfactory-server";
    ports = [
      "7777:7777/tcp"
      "7777:7777/udp"
      "8888:8888/tcp"
    ];
    volumes = [
      "/etc/localtime:/etc/localtime:ro"
      "satisfactory-server.config:/config"
    ];
  };

  systemd.services.podman-satisfactory-server.serviceConfig.Restart =
    lib.mkForce "always";
}
