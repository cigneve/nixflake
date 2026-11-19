{ inputs, ... }: {
  nixpkgs.overlays = [
    inputs.asus-numberpad-driver.overlays.default
  ];
}
