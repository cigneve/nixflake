{
  lib,
  pkgs,
  ...
}: {
  cig.networking.nixos = {
    pkgs,
    inputs',
    ...
  }: {
    networking.firewall.enable = true;
    networking.nftables.enable = true;

    # networking.nameservers = ["1.1.1.1#one.one.one.one" "1.0.0.1#one.one.one.one"];

    # systemd-resolved instead of dhcpcd
    networking.useDHCP = false;
    networking.dhcpcd.enable = false;
    # networking.enableIPv6 = true; # TODO
    # https://unix.stackexchange.com/questions/459991 TODO:mdns for resolved
    services.resolved = {
      enable = true;
      # dnssec = "true"; "opportunistic"
      dnssec = "false";
      # fallbackDns = ["1.1.1.1#one.one.one.one" "1.0.0.1#one.one.one.one"];
      # extraConfig = ''
      #   DNSOverTLS=yes / allow-downgrade
      # '';
    };

    # Wired: systemd-networkd
    # networking.useNetworkd = true;
    # systemd.network.networks."40-wired" = {
    #   matchConfig = {Name = lib.mkForce "enp* eth*";};
    #   DHCP = "yes";
    #   networkConfig = {
    #     IPv6PrivacyExtensions = "yes";
    #   };
    # };

    # TODO: Anonymize=yes ? Makes requests grow in size though

    # TODO: Not necessary since iwd handles it?
    # systemd.network.networks."40-wireless" = {
    #   matchConfig = { Name = lib.mkForce "wlp* wlan*"; };
    #   networkConfig = {
    #     IgnoreCarrierLoss="3s";
    #   };
    # };

    # Wireless: networkmanager
    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };
    # 1. Disable NetworkManager Wi-Fi power saving
    networking.networkmanager.wifi.powersave = false;

    # 2. Configure Intel iwlwifi/iwlmvm drivers for maximum throughput & stability
    boot.extraModprobeConfig = ''
      options iwlwifi power_save=0
      options iwlmvm power_scheme=1
      options iwlwifi uapsd_disable=1
    '';
    environment.systemPackages = with pkgs; [openvpn];
  };
}
