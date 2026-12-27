{
  fileSystems."/nix".neededForBoot = true;

  disko.devices.disk.main = {
    # Prefer /dev/disk/by-id/ over /dev/sda
    device = "/dev/sda";
    type = "disk";

    content = {
      type = "gpt";

      partitions = {
        boot = {
          name = "boot";
          size = "1M";
          type = "EF02"; # BIOS boot partition
        };

        esp = {
          name = "ESP";
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        swap = {
          name = "swap";
          size = "4G";
          content = {
            type = "swap";
            resumeDevice = true;
          };
        };

        root = {
          name = "root";
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              # Matches "path @root" on disk
              "/@root" = {
                mountpoint = "/";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };

              # Matches "path nix" on disk
              "/nix" = {
                mountpoint = "/nix";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
            };
          };
        };
      };
    };
  };

  disko.devices.disk.storage = {
    device = "/dev/sdb";
    type = "disk";
    content = {
      type = "gpt";
      partitions.data = {
        name = "data";
        size = "100%";
        content = {
          type = "btrfs";
          extraArgs = [ "-f" ];
          mountpoint = "/storage";
          mountOptions = [
            "compress=zstd"
            "noatime"
          ];
        };
      };
    };
  };
}
