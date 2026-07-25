{
  cig.gaming.nixos = { pkgs, ... }: {
    hardware.graphics = {
  enable = true;
  enable32Bit = true; # Essential for 32-bit Steam UI / GLX visuals
};

programs.steam = {
  enable = true;
}; environment.systemPackages = with pkgs; [ steam ]; };
}
