{ config, lib, ... }:

{
  # Encrypted env file: ADMIN_TOKEN=$argon2id$... (no quotes or doubled dollars).
  age.secrets.vaultwarden-env = {
    file = ../secrets/vaultwarden-env.age;
    owner = "root";
    group = "root";
    mode = "0400";
  };

  virtualisation.oci-containers.containers.vaultwarden = {
    image = "docker.io/vaultwarden/server:1.38.0@sha256:56a42f2a8c00a9cdc4ba9e4bcbbe752799d2fa602544b380aa487ca1013ff950";
    environment = {
      DOMAIN = "https://vault.${config.fleet.tailscale.magicDnsSuffix}";
      SIGNUPS_ALLOWED = "false";
      INVITATIONS_ALLOWED = "true";
    };
    environmentFiles = [ config.age.secrets.vaultwarden-env.path ];
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "vault";
      "docktail.service.port" = "80";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    networks = [ "proxy" ];
    volumes = [
      "/etc/localtime:/etc/localtime:ro"
      "vaultwarden.data:/data"
    ];
  };

  systemd.services.podman-vaultwarden.serviceConfig.Restart =
    lib.mkForce "always";
}
