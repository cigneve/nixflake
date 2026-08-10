{
  cig,
  lib,
  ...
}:
{
  cig.plasma.nixos = { pkgs, ... }: {
    programs.kdeconnect.enable = true;

    # Automatically decrypt kwallet on login
    # Needs user password = kwallet password
    security.pam.services.sddm.kwallet.enable = true;

    environment.systemPackages = with pkgs; [
      kdePackages.kdeconnect-kde
      kdePackages.flatpak-kcm
    ];
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      # plasma-browser-integration
      konsole
      oxygen
      kate
      elisa
    ];
    environment.systemPackages = [
      (pkgs.kdePackages.spectacle.override {
        tesseractLanguages = [
          "eng"
          "tur"
        ];
      })
    ];

    # Ensure PipeWire is active for Wayland screen sharing
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };
    services = {
      # Scaling factor for fonts and graphical elements on the screen
      xserver = {
        dpi = 244;
        enable = true;
        exportConfiguration = true;
      };
      libinput.enable = true;
      desktopManager = {
        plasma6.enable = true;
      };
      displayManager = {
        sddm = {
          enable = true;
          autoNumlock = true;

          wayland = {
            enable = true;
            compositor = "kwin";
          };

          settings = {
            Theme = {
              # CursorTheme = "layan-border_cursors";
            };
          };
          # theme = "breeze";
        };
        defaultSession = "plasma";
      };

      # ---------------------------------------------------------------------
      # Video settings that go hand-in-hand with OpenGL
      # ---------------------------------------------------------------------
    };
  };
}
