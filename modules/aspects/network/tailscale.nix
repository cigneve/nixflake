{
  cig.network._.tailscale.nixos =
    {
      config,
      pkgs,
      ...
    }:
    {
      services.tailscale = {
        enable = true;
        useRoutingFeatures = "both";
        authKeyFile = config.sops.secrets.tskey.path;
      };
      networking.firewall.checkReversePath = "loose";
      services.networkd-dispatcher = {
        enable = true;
        rules."50-tailscale-optimizations" = {
          onState = [ "routable" ];
          script = ''
            ${pkgs.ethtool}/bin/ethtool -K eth0 rx-udp-gro-forwarding on rx-gro-list off
          '';
        };
      };
      # environment.persistence."/persist" = {
      #   directories = [
      #     "/var/lib/tailscale"
      #   ];
      # };
      sops.secrets.tskey = { };
    };
}
