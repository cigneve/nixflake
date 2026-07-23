{ inputs, ... }: {
  # ==========================================
  # CADDY - Reverse Proxy
  # ==========================================
  cig.services._.caddy.nixos =
    { pkgs, ... }:
    let
      # Define the Caddyfile declaratively.
      # Because containers in a pod share a network namespace, 127.0.0.1 routes to the other containers.
      caddyfile = pkgs.writeText "Caddyfile" ''
         {
             debug
             log {
                 output stderr
                 format console
             }
             # Explicitly force Caddy to use Tailscale for local cert issuance
             local_certs {
                 tls tailscale
             }
         }

         elitedesk.hake-rainbow.ts.net:8096 {
             reverse_proxy 127.0.0.1:18096
         }
         elitedesk.hake-rainbow.ts.net:9696 {
             reverse_proxy 127.0.0.1:19696
         }
         elitedesk.hake-rainbow.ts.net:8989 {
             reverse_proxy 127.0.0.1:18989
         }
         elitedesk.hake-rainbow.ts.net:7878 {
             reverse_proxy 127.0.0.1:17878
         }
         elitedesk.hake-rainbow.ts.net:8686 {
             reverse_proxy 127.0.0.1:18686
         }
         elitedesk.hake-rainbow.ts.net:8787 {
             reverse_proxy 127.0.0.1:18787
         }
         elitedesk.hake-rainbow.ts.net:6767 {
             reverse_proxy 127.0.0.1:16767
         }
         elitedesk.hake-rainbow.ts.net:8090 {
             reverse_proxy 127.0.0.1:18090
         }
         elitedesk.hake-rainbow.ts.net:5232 {
             reverse_proxy 127.0.0.1:15232
         }
        }
      '';
    in
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.quadlet-nix.nixosModules.quadlet
      ];
      virtualisation.quadlet.enable = true;
      virtualisation.quadlet.containers.caddy = {
        autoStart = true;
        containerConfig = {
          image = "docker.io/library/caddy:alpine";

          networks = [ "host" ];
          publishPorts = [
            "80:80" # Let's Encrypt HTTP challenge
            "443:443"
          ];

          volumes = [
            # Mount the Nix-generated Caddyfile as read-only
            "${caddyfile}:/etc/caddy/Caddyfile:ro,Z"
            # Persistent storage for Let's Encrypt certificates is critical to avoid rate limits
            "/persistent/storage/caddy/data:/data:Z,U"
            "/persistent/storage/caddy/config:/config:Z,U"
            "/var/run/tailscale/tailscaled.sock:/var/run/tailscale/tailscaled.sock"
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
