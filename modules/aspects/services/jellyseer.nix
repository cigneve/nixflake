{ inputs, ... }:
{
  # ==========================================
  # SEERR - Media Request Manager
  # ==========================================
  cig.services._.seerr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.seerr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "ghcr.io/seerr-team/seerr:latest";

        # # equivalent to init: true
        # init = true;

        volumes = [
          "/persistent/storage/seerr/config:/app/config:Z,U"
        ];

        environments = {
          "LOG_LEVEL" = "debug";
          "TZ" = "Europe/Istanbul";
          "PUID" = "0";
          "PGID" = "0";
        };

        # Direct translation of your docker-compose healthcheck
        healthCmd = "${pkgs.wget}/bin/wget --no-verbose --tries=1 --spider http://localhost:5055/api/v1/settings/public || exit 1";
        healthStartPeriod = "20s";
        healthTimeout = "3s";
        healthInterval = "15s";
        healthRetries = 3;
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/seerr/config"
        ];
      };
    };
  };
}
