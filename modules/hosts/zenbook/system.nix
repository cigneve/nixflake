{
  inputs,
  cig,
  den,
  ...
}:
{
  den.hosts.x86_64-linux.zenbook= {
    description = "Zenbook";
    users.baba = { };
  };

  den.aspects.zenbook = {
    includes = with cig; [
      cig.ssh

      torrent

      plasma
      editors._.helix
      terminal._.ghostty
      shells._.fish
      
      security._.sops
      lab._.cloudflare
      cig.network._.tailscale
      (den.batteries.vm-autologin "baba")
    ];
    nixos = {lib,...}:{
      imports = [
        inputs.disko.nixosModules.disko
        inputs.impermanence.nixosModules.impermanence
        ./_disko.nix
      ];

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

        # 'baba' kullanıcısına özel kalıcı dizinler
        users.baba = {
          directories = [
            "Downloads"
            "Documents"
            "Pictures"
            "Videos"
            "Projects"
            ".local/share/keyrings"
            ".gnupg"
            ".ssh"
          ];
        };
      };
      # Systemd initrd aktifse
      boot.initrd.systemd.enable = false;

      boot.initrd.postResumeCommands = lib.mkAfter ''
        mkdir /btrfs_tmp
        mount /dev/nvme0n1p2 /btrfs_tmp
        if [[ -e /btrfs_tmp/root ]]; then
            mkdir -p /btrfs_tmp/old_roots
            timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/root)" "+%Y-%m-%-d_%H:%M:%S")
            mv /btrfs_tmp/root "/btrfs_tmp/old_roots/$timestamp"
        fi

        delete_subvolume_recursively() {
            IFS=$'\n'
            for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                delete_subvolume_recursively "/btrfs_tmp/$i"
            done
            btrfs subvolume delete "$1"
        }

        for i in $(find /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +30); do
            delete_subvolume_recursively "$i"
        done

        btrfs subvolume create /btrfs_tmp/root
        umount /btrfs_tmp
      '';
      boot.loader.systemd-boot.enable = true;
      system.stateVersion = "26.05";
      boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" "vmd"];
    };
  };
}
