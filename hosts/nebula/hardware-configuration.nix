{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot = {
    initrd.availableKernelModules =
      [ "xhci_pci" "ahci" "nvme" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
    initrd.kernelModules = [ ];
    kernelModules = [ "kvm-intel" ];
    extraModulePackages = [ ];

    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 10;
      systemd-boot.enable = true;
    };

    initrd.luks.devices = {
      "luks-50395bdb-22e7-4693-a592-3d18fa3734cc".device =
        "/dev/disk/by-uuid/50395bdb-22e7-4693-a592-3d18fa3734cc";

      "luks-7d2c3fcc-06ca-4564-90e3-894c1087efe8".device =
        "/dev/disk/by-uuid/7d2c3fcc-06ca-4564-90e3-894c1087efe8";

      "luks-8958923d-cf24-4700-bca3-ecfd75fc6fd2".device =
        "/dev/disk/by-uuid/8958923d-cf24-4700-bca3-ecfd75fc6fd2";
    };
    plymouth = {
      enable = true;
      font =
        "${pkgs.jetbrains-mono}/share/fonts/truetype/JetBrainsMono-Regular.ttf";
      themePackages = [ pkgs.catppuccin-plymouth ];
      theme = "catppuccin-macchiato";

    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/89d4fc6f-912f-4931-a1fa-d914d7434253";
      fsType = "btrfs";
      options = [ "subvol=@" ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/9871-96D2";
      fsType = "vfat";
    };

    "/home" = {
      device = "/dev/disk/by-uuid/8a8e0095-673d-4130-8bc8-50827fc38a6e";
      fsType = "btrfs";
    };

  };

  swapDevices =
    [{ device = "/dev/disk/by-uuid/4a292240-47de-4cb7-8c72-636c677a292a"; }];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  hardware.cpu.intel.updateMicrocode =
    lib.mkDefault config.hardware.enableRedistributableFirmware;

  hardware = {
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vaapiVdpau
        libvdpau-va-gl
      ];
    };

    nvidia = {
      open = false;
      modesetting.enable = true;
      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };
}
