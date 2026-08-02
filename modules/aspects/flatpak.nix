{ inputs, ... }: {
  cig.flatpak.nixos = {
    imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];
    services.flatpak = {
      enable = true;

      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          name = "flathub-beta";
          location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
        }
      ];

      packages = [
        "com.cherry_ai.CherryStudio"
      ];
    };

    environment.persistence."/persist".directories = [
      "/var/lib/flatpak"
    ];
  };
}
