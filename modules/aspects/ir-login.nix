{
  cig.ir-login.nixos = { config, ... }: {
    # configuration.nix

    services.linux-enable-ir-emitter.enable = true; # Kamera IR ışığını yakmak için

    services.howdy = {
      enable = true;
      control = "optional";
      settings = {
        video = {
          # Burayı birazdan doğru kamera yolu ile güncelleyeceğiz
          device_path = "/dev/video2";
          timeout = 2;

        };
      };
    };
    security.pam = {
      howdy.enable = true;
      # PAM (Authentication) Entegrasyonu
      services = {
        polkit.howdy.control = "[success=1 default=ignore]";
        sudo.howdy.control = "sufficient"; # Sudo komutlarında yüz tanıma
        # login.howdy.control = "sufficient"; # TTY / Konsol girişinde
        # sddm.howdy.control = "sufficient"; # KDE SDDM kullanıyorsanız
        kde.howdy.control = "sufficient"; # KDE SDDM kullanıyorsanız
      };
    };
  };
}
