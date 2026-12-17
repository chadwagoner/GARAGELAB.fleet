{ lib, ... }:

{
  virtualisation.oci-containers.containers.adguard = {
    image = "docker.io/adguard/adguardhome:v1.0.2@sha256:bf07bd1fcdc47c4b5878897442d77ff8ed103de9cbe65c6b1d868829bf86d152";
    networks = [ "host" ];
    volumes = [
      "/etc/localtime:/etc/localtime:ro"
      "adguard-config:/opt/adguardhome/conf"
      "adguard-data:/opt/adguardhome/work"
    ];
  };

  systemd.services.podman-adguard.serviceConfig.Restart =
    lib.mkForce "always";

  networking.firewall = {
    allowedTCPPorts = [
      53
      80
      3000
    ];
    allowedUDPPorts = [ 53 ];
  };
}
