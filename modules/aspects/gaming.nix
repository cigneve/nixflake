{
  cig.gaming.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      steam
    ];
  };
}
