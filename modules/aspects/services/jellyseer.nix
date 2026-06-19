{
  inputs,
  ...
}:
{
  cig.services._.jellyseerr.nixos =
    {
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.quadlet-nix.nixosModules.quadlet
      ];

      virtualisation.quadlet.enable = true;
      home-manager.users.services = {
        imports = [
          inputs.quadlet-nix.homeManagerModules.quadlet
        ];
        virtualisation.quadlet.pods.arr-pod.podConfig.publishPorts = [ "5055:5055" ];

        virtualisation.quadlet.containers.jellyseerr = {
          autoStart = true;
          containerConfig = {
            image = "docker.io/fallenbagel/jellyseerr:latest";
            pod = "arr-pod.pod";
            volumes = [
              "/persistent/storage/jellyseerr/config:/config:Z,U"
            ];
            environments = {
              "PUID" = "0";
              "PGID" = "0";
              "TZ" = "Etc/UTC";
            };
          };
          serviceConfig = {
            ExecStartPre = [
              "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/jellyseerr/config"
            ];
          };
        };

      };
    };
}
