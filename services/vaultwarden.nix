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
    image = "docker.io/vaultwarden/server:1.37.5@sha256:4fe17f415f90087377d37c755e0ea3cf189dcc6794e49cdd2a9adbb4937d9e1f";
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
