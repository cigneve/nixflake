{
  inputs,
  ...
}:
{
  # ==========================================
  # GRIMMORY - Book Library Manager
  # ==========================================
  cig.services._.grimmory.nixos =
    {
      pkgs,
      ...
    }:
    let
      dataLocation = "/storage/grimmory/data";
      booksLocation = "/storage/grimmory/books";
      bookdropLocation = "/storage/grimmory/bookdrop";
      mariadbConfigLocation = "/storage/grimmory/mariadb/config";
      podName = "grimmory-pod";
      dbPassword = "ChangeMe_Grimmory_2025!";
    in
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
          pods."${podName}" = {
            podConfig = {
              name = podName;
              publishPorts = [ "6060:6060" ];
            };
          };

          containers = {
            grimmory = {
              autoStart = true;
              containerConfig = {
                image = "docker.io/grimmory/grimmory:latest";
                pod = "${podName}.pod";
                volumes = [
                  "${dataLocation}:/app/data:Z,U"
                  "${booksLocation}:/books:Z,U"
                  "${bookdropLocation}:/bookdrop:Z,U"
                ];
                environments = {
                  "USER_ID" = "1000";
                  "GROUP_ID" = "1000";
                  "TZ" = "Etc/UTC";
                  "DATABASE_URL" = "jdbc:mariadb://127.0.0.1:3306/grimmory";
                  "DATABASE_USERNAME" = "grimmory";
                  "DATABASE_PASSWORD" = dbPassword;
                  "API_DOCS_ENABLED" = "false";
                  "DISK_TYPE" = "LOCAL";
                };
                healthCmd = "wget -q -O - http://localhost:6060/api/v1/healthcheck || exit 1";
                healthInterval = "60s";
                healthTimeout = "10s";
                healthRetries = 5;
                healthStartPeriod = "60s";
              };
              serviceConfig = {
                RestartSec = "10";
                Restart = "always";
                ExecStartPre = [
                  "-${pkgs.coreutils}/bin/mkdir -p ${dataLocation}"
                  "-${pkgs.coreutils}/bin/mkdir -p ${booksLocation}"
                  "-${pkgs.coreutils}/bin/mkdir -p ${bookdropLocation}"
                ];
              };
              unitConfig = {
                after = [ "grimmory-mariadb.service" ];
                requires = [ "grimmory-mariadb.service" ];
              };
            };

            grimmory-mariadb = {
              containerConfig = {
                image = "lscr.io/linuxserver/mariadb:11.4.5";
                pod = "${podName}.pod";
                volumes = [
                  "${mariadbConfigLocation}:/config:Z,U"
                ];
                environments = {
                  "PUID" = "1000";
                  "PGID" = "1000";
                  "TZ" = "Etc/UTC";
                  "MYSQL_ROOT_PASSWORD" = "ChangeMe_MariaDBRoot_2025!";
                  "MYSQL_DATABASE" = "grimmory";
                  "MYSQL_USER" = "grimmory";
                  "MYSQL_PASSWORD" = dbPassword;
                };
                healthCmd = "mariadb-admin ping -h localhost || exit 1";
                healthInterval = "5s";
                healthTimeout = "5s";
                healthRetries = 10;
              };
              serviceConfig = {
                RestartSec = "10";
                Restart = "always";
                ExecStartPre = [
                  "-${pkgs.coreutils}/bin/mkdir -p ${mariadbConfigLocation}"
                ];
              };
            };
          };
        };
      };
    };
}
