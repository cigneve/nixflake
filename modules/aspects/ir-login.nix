{
  cig.ir-login.nixos = {
    # configuration.nix

    services.linux-enable-ir-emitter.enable = true; # Kamera IR ışığını yakmak için

    services.howdy = {
      enable = true;
      settings = {
        core = {
          # PAM üzerinden doğrulamada Howdy yeterli mi olsun (pass/fail)
          # "sufficient" yaparsanız yüzünüzü tanıdığı an şifre sormadan açar.
          # "required" yaparsanız 2FA gibi hem yüz hem şifre ister.
          control = "sufficient";
        };
        video = {
          # Burayı birazdan doğru kamera yolu ile güncelleyeceğiz
          device_path = "/dev/video2";
        };
      };
    };

    # PAM (Authentication) Entegrasyonu
    security.pam.services = {
      sudo.howdyAuth = true; # Sudo komutlarında yüz tanıma
      login.howdyAuth = true; # TTY / Konsol girişinde
      gdm-password.howdyAuth = true; # GNOME kullanıyorsanız
      sddm.howdyAuth = true; # KDE SDDM kullanıyorsanız
      hyprlock.howdyAuth = true; # Hyprland kilit ekranı kullanıyorsanız
    };
  };
}
