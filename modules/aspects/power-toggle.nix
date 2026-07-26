{
  cig.power-toggle.nixos =
    { config, pkgs, ... }:

    let
      # Ekran adınızı kscreen-doctor -o çıktısına göre değiştirin
      displayOutput = "eDP-1";

      # AC (Priz) Scripti: 120Hz + HDR Açık
      setAcProfile = pkgs.writeShellScriptBin "set-ac-display" ''
        # XDG_RUNTIME_DIR ve WAYLAND_DISPLAY tespiti (kscreen-doctor'ın doğru kullanıcı oturumuna erişmesi için)
        USER=$(who | grep '(' | head -n1 | awk '{print $1}')
        USER_ID=$(id -u "$USER")

        export XDG_RUNTIME_DIR="/run/user/$USER_ID"
        export WAYLAND_DISPLAY="wayland-0"

        # kscreen-doctor ile 120Hz ve HDR aktifleştirme
        su "$USER" -c "${pkgs.kdePackages.kscreen}/bin/kscreen-doctor output.${displayOutput}.mode.1 output.${displayOutput}.hdr.enable"
      '';

      # Batarya Scripti: 60Hz + HDR Kapalı
      setBatteryProfile = pkgs.writeShellScriptBin "set-battery-display" ''
        USER=$(who | grep '(' | head -n1 | awk '{print $1}')
        USER_ID=$(id -u "$USER")

        export XDG_RUNTIME_DIR="/run/user/$USER_ID"
        export WAYLAND_DISPLAY="wayland-0"

        # kscreen-doctor ile 60Hz ve HDR kapatma
        su "$USER" -c "${pkgs.kdePackages.kscreen}/bin/kscreen-doctor output.${displayOutput}.mode.0 output.${displayOutput}.hdr.disable"
      '';
    in
    {
      # Gereksiz paket çakışmalarını önlemek için sistem paketlerine ekleme
      environment.systemPackages = [
        pkgs.kdePackages.kscreen
      ];

      # Güç durumu değişimlerini yakalayan udev kuralları
      services.udev.extraRules = ''
        # Şarja takıldığında (AC)
        SUBSYSTEM=="power_supply", ATTR{online}=="1", RUN+="${setAcProfile}/bin/set-ac-display"

        # Şarjdan çıkarıldığında (Batarya)
        SUBSYSTEM=="power_supply", ATTR{online}=="0", RUN+="${setBatteryProfile}/bin/set-battery-display"
      '';
    };
}
