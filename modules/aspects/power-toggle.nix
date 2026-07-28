{
  cig.power-toggle.nixos =
    { config, pkgs, ... }:

    let
      displayOutput = "eDP-1";
    in
    {
      services.power-profiles-daemon.enable = true;

      environment.systemPackages = [
        pkgs.kdePackages.libkscreen
        pkgs.power-profiles-daemon
      ];

      # 1. KULLANICI SERVİSLERİ (User-level systemd services)
      # Bu servisler doğrudan sizin KDE/Wayland oturumunuz içerisinde çalışır.
      systemd.user.services = {
        # AC Servisi
        display-ac-sync = {
          description = "AC Power Display Profile (120Hz + HDR Enabled)";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor output.${displayOutput}.mode.2880x1800@120 output.${displayOutput}.hdr.enable";
          };
        };

        # Batarya Servisi
        display-bat-sync = {
          description = "Battery Display Profile (60Hz + HDR Disable)";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor output.${displayOutput}.mode.2880x1800@60 output.${displayOutput}.hdr.disable";
          };
        };
      };

      # 2. SİSTEM SERVİSLERİ (CPU profili için)
      systemd.services = {
        power-profile-ac = {
          description = "Set CPU Profile to Performance";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
          };
        };

        power-profile-battery = {
          description = "Set CPU Profile to Power-Saver";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver";
          };
        };
      };

      # 2. UDEV KURALLARI
      # udev sadece ilgili kullanıcı servisini ve power-profiles-daemon'ı tetikler.
      services.udev.extraRules = ''
        # Prizde (AC0 = 1)
        SUBSYSTEM=="power_supply", KERNEL=="AC0", ATTR{online}=="1", \
          TAG+="systemd", \
          ENV{SYSTEMD_WANTS}+="power-profile-ac.service", \
          ENV{SYSTEMD_USER_WANTS}+="display-ac-sync.service"

        # Bataryada (AC0 = 0)
        SUBSYSTEM=="power_supply", KERNEL=="AC0", ATTR{online}=="0", \
          TAG+="systemd", \
          ENV{SYSTEMD_WANTS}+="power-profile-battery.service", \
          ENV{SYSTEMD_USER_WANTS}+="display-bat-sync.service"
      '';
    };
}
