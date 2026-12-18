let
  admin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFj6f+QSQTQzgUEXdI+ZaP4WEuyRL5p6X91NxlZOIG0Q";
  cobra = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIUS8G9GBmVNBtWg34UFVYn06WN9mLyKsIIeSBOCL2m3";
  edge-1217 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDRIHsOoPZ8h3T3oaX8YXefEK7CaLXJMgew/JJ1uoWRn";
  edge-6201 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMwK+Hi8ehyrglyiSsKpwePlDUKfhN3FHv0Bw8EVh1H";

in {
  # ------------------------------------------------------------
  # HOST SPECIFIC
  # ------------------------------------------------------------
  "cobra-fastmail-icloud-sync-env.age".publicKeys = [
    admin
    cobra
  ];

  "edge-6201-fastmail-meeting-nudger-env.age".publicKeys = [
    admin
    edge-6201
  ];

  "cobra-beszel-agent.age".publicKeys = [
    admin
    cobra
  ];

  "cobra-homarr-encryption-key.age".publicKeys = [
    admin
    cobra
  ];

  "cobra-container-backup-restic-password.age".publicKeys = [
    admin
    cobra
  ];

  "cobra-home-assistant-zigbee2mqtt-frontend-auth-token.age".publicKeys = [
    admin
    cobra
  ];

  # ------------------------------------------------------------
  # GENERAL
  # ------------------------------------------------------------
  "github-pat.age".publicKeys = [
    admin
    cobra
    edge-6201
  ];

  "beszel-agent.age".publicKeys = [
    admin
    cobra
    edge-1217
    edge-6201
  ];

  "docktail-oauth.age".publicKeys = [
    admin
    cobra
  ];

  "pocket-id-encryption-key.age".publicKeys = [
    admin
    cobra
  ];

  "vaultwarden-env.age".publicKeys = [
    admin
    cobra
  ];

  "tailscale-oauth.age".publicKeys = [
    admin
    cobra
    edge-1217
    edge-6201
  ];
}
