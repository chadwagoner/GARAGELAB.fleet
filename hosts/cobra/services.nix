{ config, ... }:

{
  imports = [
    ../../services/actual-budget.nix
    ../../services/adguard.nix
    ../../services/apprise.nix
    ../../services/beszel-agent-intel.nix
    ../../services/beszel.nix
    ../../services/cleanuparr.nix
    ../../services/cookcli.nix
    ../../services/docktail.nix
    ../../services/fastmail-icloud-sync.nix
    ../../services/homarr.nix
    ../../services/home-assistant.nix
    ../../services/home-assistant-matter.nix
    # ../../services/home-assistant-mosquitto.nix
    # ../../services/home-assistant-zigbee2mqtt.nix
    ../../services/maintainerr.nix
    ../../services/nzbget.nix
    ../../services/plex.nix
    ../../services/profilarr.nix
    ../../services/prowlarr.nix
    ../../services/pulsarr.nix
    ../../services/radarr.nix
    ../../services/reelforge.nix
    ../../services/signal-api.nix
    ../../services/sonarr.nix
    ../../services/tracearr.nix
    # ../../services/tunarr.nix
    ../../services/vaultwarden.nix
    # GAME SERVERS
    ../../services/minecraft-server.nix
    # ../../services/satisfactory-server.nix
  ];

  age.secrets.github-pat = {
    file = ../../secrets/github-pat.age;
    owner = "root";
    group = "root";
    mode = "0400";
  };

  fleet.service.fastmail-icloud-sync = {
    enable = true;
    dryRun = false;
    registryPasswordFile = config.age.secrets.github-pat.path;
  };
}
