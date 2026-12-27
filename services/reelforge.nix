{ config, lib, pkgs, ... }:

let
  media = config.fleet.nfs.mounts.media;
  tv = "${media.mountPoint}/tv";
  render = "/dev/dri/renderD128";
in
{
  virtualisation.oci-containers.containers.reelforge = {
    image = "ghcr.io/chadwagoner/reelforge:0.1.0@sha256:c8428f7e65553f8429b7c4aeced8eb9c251daeb30f66f962141504ed1ba61fab";
    login = {
      registry = "ghcr.io";
      username = "chadwagoner";
      passwordFile = config.age.secrets.github-pat.path;
    };
    user = "1000:100";
    networks = [ "proxy" ];
    devices = [ "${render}:${render}" ];
    labels = {
      "docktail.service.enable" = "true";
      "docktail.service.name" = "reelforge";
      "docktail.service.port" = "8080";
      "docktail.service.network" = "proxy";
      "docktail.service.protocol" = "http";
      "docktail.service.service-port" = "443";
      "docktail.service.service-protocol" = "https";
    };
    volumes = [
      "reelforge-config:/config:U"
      "${tv}:/media/tv:ro"
    ];
    extraOptions = [
      "--read-only"
      "--tmpfs=/tmp:rw,nosuid,nodev,noexec,size=32m"
      "--security-opt=no-new-privileges"
      "--cap-drop=ALL"
    ];
    # Bootstrap in the persistent volume as the service user, never in the Nix store.
    cmd = [
      "sh"
      "-ec"
      ''
        umask 077
        if [ ! -e /config/password ]; then
          python3 -c 'import secrets; open("/config/password", "x").write(secrets.token_urlsafe(24) + "\n")'
        fi
        exec python3 -m uvicorn reelforge.api:create_app --factory --host 0.0.0.0 \
          --port 8080 --no-proxy-headers --no-access-log
      ''
    ];
  };

  systemd.services.podman-reelforge = {
    unitConfig.RequiresMountsFor = [ media.mountPoint ];
    preStart = lib.mkBefore ''
      test -d ${lib.escapeShellArg tv}
      test ! -L ${lib.escapeShellArg tv}
      ${pkgs.util-linux}/bin/findmnt -n -t nfs,nfs4 \
        -S ${lib.escapeShellArg "${media.server}:${media.export}"} \
        -T ${lib.escapeShellArg tv} >/dev/null
    '';
    serviceConfig.Restart = lib.mkForce "always";
  };
}
