{
  inputs,
  ...
}:
{
  # ==========================================
  # RADICALE - CalDAV & CardDAV Server
  # ==========================================
  cig.services._.radicale.nixos =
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

        virtualisation.quadlet = {
          containers.radicale = {
            autoStart = true;
            containerConfig = {
              image = "docker.io/tomsquest/docker-radicale:latest";
              publishPorts = [ "15232:5232" ];
              volumes = [
                # Persistent storage for configuration and calendar data files
                "/storage/radicale/data:/data:Z,U"
                "/storage/radicale/config:/config:ro"
              ];
              environments = {
                "TAKE_FILE_OWNERSHIP" = "true";
              };
            };
            serviceConfig = {
              ExecStartPre = [
                "-${pkgs.coreutils}/bin/mkdir -p /storage/radicale/data"
                "-${pkgs.coreutils}/bin/mkdir -p /storage/radicale/config"
              ];
            };
          };
        };
      };
    };
}
