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
      gaming
      cig.ssh
      fonts
      security._.sops

      torrent

      plasma
      shells._.fish
      linuxSystem._.pipewire
      ir-login
      power-toggle

      flatpak

      graphical._.sway

      nix-ld
      network._.tailscale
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
          powerOnBoot = false;
        };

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
        environment.systemPackages = [ pkgs.qalculate-qt pkgs.dnsmasq];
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
      };
  };
}
