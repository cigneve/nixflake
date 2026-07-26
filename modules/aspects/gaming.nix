{
  cig.gaming.nixos = { pkgs, ... }: {
    hardware.graphics = {
      enable = true;
      enable32Bit = true; # Essential for 32-bit Steam UI / GLX visuals
      extraPackages = with pkgs; [
        intel-media-driver
      ];
    };
    # Bazen Chiaki varsayılan sürücüyü seçemez, açıkça belirtmek faydalı olabilir:
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD"; # Eski GPU'larda "i965" yapılır
    };
    programs.steam = {
      enable = true;
    };
    environment.systemPackages = with pkgs; [ steam chiaki-ng];
  };
}
