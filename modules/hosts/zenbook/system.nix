{
  inputs,
  cig,
  den,
  ...
}:
{
  den.hosts.x86_64-linux.zenbook = {
    description = "Zenbook";
    users.baba = { };
  };

  den.aspects.zenbook = {
    includes = with cig; [
      # focus
      gaming
      cig.ssh
      fonts
      security._.sops

      torrent

      plasma
      shells._.fish
      linuxSystem._.pipewire
      ir-login
      # power-toggle

      develop._.system

      flatpak

      # graphical._.sway

      # networking
      nix-ld
      network._.tailscale
      nix-ld
      podman
      network._.tailscale
      networking
      impermanence._.systemd
      (den.batteries.vm-autologin "baba")
    ];
    nixos =
      {
        lib,
        pkgs,
        utils,
        ...
      }:
      {

        i18n.inputMethod = {
          enable = true;
          type = "ibus";
          # fcitx5.addons = with pkgs; [
          #   fcitx5-mozc
          #   fcitx5-gtk
          # ];
        };
        # Enable Libvirtd and QEMU
        virtualisation.libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = true;
            swtpm.enable = true; # Needed for TPM emulation (Windows 11 support)
            # Enable virtio-fs if you plan to share folders with guest VMs
            vhostUserPackages = with pkgs; [ virtiofsd ];
          };
        };

        # Enable Virt-Manager GUI tool
        programs.virt-manager.enable = true;

        # Add your user to the libvirtd group to allow managing VMs without root
        users.users.baba.extraGroups = [ "libvirtd" ];

        # (Optional) Enable SPICE USB Redirection for passing USB devices into guests
        virtualisation.spiceUSBRedirection.enable = true;
        imports = [
          inputs.disko.nixosModules.disko
          inputs.impermanence.nixosModules.impermanence
          inputs.asus-numberpad-driver.nixosModules.default
          ./_disko.nix
        ];
        hardware.bluetooth = {
          enable = true;
          # powerOnBoot = false;
        };

        boot.kernelPackages = pkgs.linuxPackages_latest;

        services.earlyoom.enable = true;

        services.asus-numberpad-driver = {
          enable = true;
          layout = "up5401ea";
          wayland = true;
          runtimeDir = "/run/user/1000/";
          waylandDisplay = "wayland-0";
          ignoreWaylandDisplayEnv = false;
          config = {
            # e.g. "activation_time" = "0.5";
            # More Configuration Options
          };
        };

        # Assuming gnome-calculator is installed
        environment.systemPackages = [
          pkgs.qalculate-qt
          pkgs.dnsmasq
          pkgs.gnome-network-displays
          pkgs.ngrok
        ];
        environment.localBinInPath = true;
        # Configure custom keybinding for calculator
        # dconf.settings = {
        #   "org/gnome/settings-daemon/plugins/media-keys" = {
        #     # Empty the default bindings if present
        #     calculator = [ "''" ];
        #     calculator-static = [ "''" ];

        #     # Set up custom keybinding
        #     custom-keybindings = [
        #       "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        #     ];
        #   };

        #   # Configure the custom keybinding
        #   "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        #     name = "Calculator";
        #     binding = "XF86Calculator";
        #     command = "sh -c 'if pidof qalculate-qt > /dev/null; then kill $(pidof gnome-calculator); else qalculate-qt; fi'";
        #   };
        # };

        environment.sessionVariables = {
          KWIN_FORCE_ASSUME_HDR_SUPPORT = "1";
        };

        services.thermald.enable = true;

        # TODO: add to aspect
        services.displayManager.sddm = {
          enable = true;

          # Enables experimental Wayland support
          wayland.enable = true;
        };

        # Boot esnasında /persist dizininin erken hazır olması gerekir
        fileSystems."/persist".neededForBoot = true;
        fileSystems."/boot".neededForBoot = true;

        environment.persistence."/persist" = {
          hideMounts = true;
          directories = [
            "/var/log"
            "/var/lib/bluetooth"
            "/var/lib/nixos"
            "/var/lib/howdy"
            "/var/lib/systemd/coredump"
            "/etc/NetworkManager/system-connections"
          ];
          files = [
            "/etc/machine-id"
            "/etc/ssh/ssh_host_rsa_key"
            "/etc/ssh/ssh_host_rsa_key.pub"
            "/etc/ssh/ssh_host_ed25519_key"
            "/etc/ssh/ssh_host_ed25519_key.pub"
          ];

          # TODO: i am persisting entire home for now
          # users.baba = {
          #   directories = [
          #     ".local/share/Steam"
          #     ".steam"
          #     "Downloads"
          #     "Documents"
          #     "Pictures"
          #     "Videos"
          #     "Projects"
          #     ".config/mozilla"
          #     ".config/emacs"
          #     "org"
          #     "org-roam"
          #     ".local/share/keyrings"
          #     ".gnupg"
          #     ".ssh"
          #     "bunusilme"
          #     "bunusilme2/"
          #     "bunusilme3"
          #     "Limbo" # For manual deletion
          #   ];
          #   files = [
          #     "bunusilmefile"
          #     # ".local/share/fish/fish_history"
          #   ];
          # };
        };
        # Replace with your actual UUID from Step 1
        boot.resumeDevice = "/dev/disk/by-uuid/e03c3165-0f5e-4be9-b66b-fd9565c210a4";

        boot.kernelParams = [
          # Prevents the CNVi bus from going into unresponsive L1 sub-states
          "pcie_aspm=off"
          "resume_offset=10644383"
          "acpi_sleep=s3_bios,s3_mode"
          "nowatchdog"
        ];

        boot.extraModprobeConfig = ''
          # Disable driver-level power savings that trigger the uCode timeout
          options iwlwifi power_save=0
          options iwlmvm power_scheme=1
          options iwlwifi uapsd_disable=1

          # Disable internal hardware power transitions triggering the reset
          options iwlwifi d0i3_disable=1
          # Right speaker not working
          options snd_hda_intel power_save=0 power_save_controller=N
        '';
        boot.loader.systemd-boot.enable = true;
        system.stateVersion = "26.05";
        boot.initrd.availableKernelModules = [
          "nvme"
          "xhci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
          "vmd"
        ];

        xdg.portal = {
          enable = true;
          extraPortals = [
            pkgs.xdg-desktop-portal-gtk
            pkgs.kdePackages.xdg-desktop-portal-kde
          ];
        };

      };
  };
}
