{ config, lib, ... }:

let
  encryptionKeyPath = "/run/secrets/pocket-id-encryption-key";
in
{
  age.secrets.pocket-id-encryption-key = {
    file = ../secrets/pocket-id-encryption-key.age;
    owner = "nix";
    group = "root";
    mode = "0400";
  };

  virtualisation.oci-containers.containers.id = {
    image = "ghcr.io/pocket-id/pocket-id:v3.4.0@sha256:a8ea109244b62dec1384f70715ba6a9b1a3a155f86c6bcf8792a08915f85611d";
    environment = {
      ANALYTICS_DISABLED = "true";
      APP_URL = "https://id.${config.fleet.tailscale.magicDnsSuffix}";
      ENCRYPTION_KEY_FILE = encryptionKeyPath;
      PGID = "1000";
      PUID = "1000";
      TRUST_PROXY = "true";
    };
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "id";
      "docktail.service.port" = "1411";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [
      "/etc/localtime:/etc/localtime:ro"
      "pocket-id.data:/app/data"
      "${config.age.secrets.pocket-id-encryption-key.path}:${encryptionKeyPath}:ro"
    ];
  };

  systemd.services.podman-id.serviceConfig.Restart =
    lib.mkForce "always";
}
