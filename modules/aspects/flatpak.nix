{ inputs, ... }: {
  cig.flatpak.nixos = {
    imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];
    services.flatpak = {
      enable = true;
      packages = [ "com.cherry_ai.CherryStudio" ];
      remotes = [
        {
          name = "flathub-beta";
          location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
        }
      ];
    };

    environment.persistence."/persist".directories = [
      "/var/lib/flatpak"
    ];

  };
}
