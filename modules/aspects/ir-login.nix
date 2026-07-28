{
  cig.ir-login.nixos = { config, ... }: {
    # configuration.nix

    services.linux-enable-ir-emitter.enable = true; # Kamera IR ışığını yakmak için

    services.howdy = {
      enable = true;
      control = "sufficient";
      settings = {
        video = {
          # Burayı birazdan doğru kamera yolu ile güncelleyeceğiz
          device_path = "/dev/video2";
        };
      };
    };
    security.pam = {
      howdy.enable = true;
      # PAM (Authentication) Entegrasyonu
      services = {
        polkit.howdy.control = "[success=1 default=ignore]";
        sudo.howdy.control = config.security.pam.howdy.control; # Sudo komutlarında yüz tanıma
        login.howdy.control = config.security.pam.howdy.control; # TTY / Konsol girişinde
        sddm.howdy.control = config.security.pam.howdy.control; # KDE SDDM kullanıyorsanız
      };
    };
  };
}
