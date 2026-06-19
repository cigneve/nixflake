{
  inputs,
  ...
}:
{
  # ==========================================
  # JELLYFIN - Media Server
  # ==========================================
  cig.services._.jellyfin.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet = {
      pods.arr-pod = {
        podConfig = {
          # Expose all the Web UI ports on the host via the Pod itself
          publishPorts = [
            "80:80"   # Let's Encrypt HTTP challenge
            "443:443"
          ];
        };
      };
      containers.jellyfin = {
        autoStart = true;
        containerConfig = {
          pod = "arr-pod.pod";
          image = "lscr.io/linuxserver/jellyfin:latest";
          # Optional: Add "/dev/dri:/dev/dri" under `devices = [ ... ]` for hardware transcoding
          # userns = "keep-id";
          volumes = [
            "/persistent/storage/jellyfin/config:/config:Z,U"
            "/persistent/storage/data/media:/data/media:Z,U" # Shared media root
          ];
          environments = {
            "PUID" = "0"; # Add this to bypass s6 supplementary group modification
            "PGID" = "0"; # Add this to bypass s6 supplementary group modification
            "TZ" = "Etc/UTC";
          };
        };
        serviceConfig = {
          ExecStartPre = [
            "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/jellyfin/config"
            "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media"
          ];
        };
      };
    };
  };

  # ==========================================
  # PROWLARR - Indexer Manager
  # ==========================================
  cig.services._.prowlarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.prowlarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "lscr.io/linuxserver/prowlarr:latest";
        volumes = [ "/persistent/storage/prowlarr/config:/config:Z,U" ];
        environments = {
          "PUID" = "0"; # Add this to bypass s6 supplementary group modification
          "PGID" = "0"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [ "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/prowlarr/config" ];
      };
    };
  };

  # ==========================================
  # RADARR - Movies
  # ==========================================
  cig.services._.radarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.radarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "lscr.io/linuxserver/radarr:latest";
        volumes = [
          "/persistent/storage/radarr/config:/config:Z,U"
          "/persistent/storage/data:/data:Z,U"
        ];
        environments = {
          "PUID" = "0"; # Add this to bypass s6 supplementary group modification
          "PGID" = "0"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/radarr/config"
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media/movies"
        ];
      };
    };
  };

  # ==========================================
  # SONARR - TV Shows
  # ==========================================
  cig.services._.sonarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.sonarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "lscr.io/linuxserver/sonarr:latest";
        volumes = [
          "/persistent/storage/sonarr/config:/config:Z,U"
          "/persistent/storage/data:/data:Z,U"
        ];
        environments = {
          "PUID" = "1001"; # Add this to bypass s6 supplementary group modification
          "PGID" = "1001"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/sonarr/config"
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media/tv"
        ];
      };
    };
  };

  # ==========================================
  # LIDARR - Music
  # ==========================================
  cig.services._.lidarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.lidarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "lscr.io/linuxserver/lidarr:latest";
        volumes = [
          "/persistent/storage/lidarr/config:/config:Z,U"
          "/persistent/storage/data:/data:Z,U"
        ];
        environments = {
          "PUID" = "1001"; # Add this to bypass s6 supplementary group modification
          "PGID" = "1001"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/lidarr/config"
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media/music"
        ];
      };
    };
  };

  # ==========================================
  # READARR - Books
  # ==========================================
  cig.services._.readarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.readarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        # Note: linuxserver provides readarr mostly via the :develop or :latest tag
        image = "lscr.io/linuxserver/readarr:develop";
        volumes = [
          "/persistent/storage/readarr/config:/config:Z,U"
          "/persistent/storage/data:/data:Z,U"
        ];
        environments = {
          "PUID" = "1001"; # Add this to bypass s6 supplementary group modification
          "PGID" = "1001"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/readarr/config"
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media/books"
        ];
      };
    };
  };

  # ==========================================
  # BAZARR - Subtitles
  # ==========================================
  cig.services._.bazarr.nixos = { pkgs, ... }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      inputs.quadlet-nix.nixosModules.quadlet
    ];
    virtualisation.quadlet.enable = true;
    home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
    home-manager.users.services.virtualisation.quadlet.containers.bazarr = {
      autoStart = true;
      containerConfig = {
        pod = "arr-pod.pod";
        image = "lscr.io/linuxserver/bazarr:latest";
        volumes = [
          "/persistent/storage/bazarr/config:/config:Z,U"
          "/persistent/storage/data:/data:Z,U"
        ];
        environments = {
          "PUID" = "1001"; # Add this to bypass s6 supplementary group modification
          "PGID" = "1001"; # Add this to bypass s6 supplementary group modification
          "TZ" = "Etc/UTC";
        };
      };
      serviceConfig = {
        ExecStartPre = [
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/bazarr/config"
          "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/media/subs"
        ];
      };
    };
  };

  # qbittorrent
  cig.services._.qbittorrent.nixos =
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
          containers.qbittorrent = {
            autoStart = true;
            containerConfig = {
              image = "lscr.io/linuxserver/qbittorrent:latest";
              pod = "arr-pod.pod";
              volumes = [
                "/persistent/storage/qbittorrent/config:/config:Z,U"
                "/persistent/storage/data/torrents:/data/torrents:Z,U"
              ];
              environments = {
                "PUID" = "0"; # Add this to bypass s6 supplementary group modification
                "PGID" = "0"; # Add this to bypass s6 supplementary group modification
                "TZ" = "Etc/UTC";
                "WEBUI_PORT" = "8090";
              };
            };
            serviceConfig = {
              ExecStartPre = [
                # Create standard directories
                "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/qbittorrent/config/qBittorrent/config"
                "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/data/torrents"
                
                # Declaratively update the INI file via Python
                # "+${pkgs.writers.writePython3Bin "configure-qbittorrent" { } ''
                #   import configparser
                #   import os

                #   config_path = "/persistent/storage/qbittorrent/config/qBittorrent/config/qBittorrent.ini"
                #   config = configparser.ConfigParser(interpolation=None)
                  
                #   # Keep ini keys case-sensitive
                #   config.optionxform = str 

                #   if os.path.exists(config_path):
                #       config.read(config_path)

                #   if not config.has_section("Preferences"):
                #       config.add_section("Preferences")

                #   # qBittorrent escapes the backslash for this specific key
                #   config.set("Preferences", "Downloads\\SavePath", "/data/torrents")

                #   with open(config_path, "w") as f:
                #       config.write(f)
                # ''}/bin/configure-qbittorrent"
              ];
            };
          };
        };
      };
    };

  # ==========================================
  # CADDY - Reverse Proxy
  # ==========================================
  cig.services._.caddy.nixos = { pkgs, ... }:
    let
      # Define the Caddyfile declaratively.
      # Because containers in a pod share a network namespace, 127.0.0.1 routes to the other containers.
      caddyfile = pkgs.writeText "Caddyfile" ''
        jellyfin.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:8096
        }
        prowlarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:9696
        }
        sonarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:8989
        }
        radarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:7878
        }
        lidarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:8686
        }
        readarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:8787
        }
        bazarr.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:6767
        }
        qbittorrent.sun.hake-rainbow.ts.net {
            reverse_proxy 127.0.0.1:8090
        }
      '';
    in {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.quadlet-nix.nixosModules.quadlet
      ];
      virtualisation.quadlet.enable = true;
      home-manager.users.services.imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];
      home-manager.users.services.virtualisation.quadlet.containers.caddy = {
        autoStart = true;
        containerConfig = {
          pod = "arr-pod.pod";
          image = "docker.io/library/caddy:alpine";
          volumes = [
            # Mount the Nix-generated Caddyfile as read-only
            "${caddyfile}:/etc/caddy/Caddyfile:ro,Z"
            # Persistent storage for Let's Encrypt certificates is critical to avoid rate limits
            "/persistent/storage/caddy/data:/data:Z,U"
            "/persistent/storage/caddy/config:/config:Z,U"
          ];
          environments = {
            "TZ" = "Etc/UTC";
          };
        };
        serviceConfig = {
          ExecStartPre = [
            "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/caddy/data"
            "-${pkgs.coreutils}/bin/mkdir -p /persistent/storage/caddy/config"
          ];
        };
      };
    };
}
