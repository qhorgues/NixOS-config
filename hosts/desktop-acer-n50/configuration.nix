{ pkgs, nixos-hardware, ... }:

let
    monitorsXmlContent = builtins.readFile ./monitors.xml;
    monitorsConfig = pkgs.writeText "gdm_monitors.xml" monitorsXmlContent;
in
{
    imports = [
        nixos-hardware.nixosModules.common-gpu-nvidia-nonprime
        nixos-hardware.nixosModules.common-pc-ssd
        nixos-hardware.nixosModules.common-pc
        ./hardware-configuration.nix
        ./hard-disk-storage.nix
    ];

    hardware.nvidia.open = false;
    networking.hostName = "desktop-quentin";

    systemd.tmpfiles.rules = [
        "L+ /var/lib/gdm/seat0/config/monitors.xml - gdm gdm - ${monitorsConfig}"
    ];

    mx = {
      core.network.security-mode = false;
      bootloader.secureBoot.enable = true;
      hardware = {
        cpu.vendor = "intel"; # "intel"/"amd"
        ssd.lists = [ "/" ]; # All mountpoint with a SSD
        gpu = {
          dedicated = {
            vendor = "nvidia";
            generation = "pascal";
            pciId = "10de:1c82";
            pciAddr = "01:00.0";
            drmIndex = 1;
          };
        };
      };
      desktop = "gnome"; # "cli"/"gnome"/"plasma"/"lxqt"
      fonts.enable = true;
      services = {
        flatpak.enable = true; # Flatpak runtime; apps installed with `flatpak install`
        modulix-daemon.testMode = true;
        modulix-daemon.testUser = "quentin";
      };
      programs = { # Enable some system app
        home-manager = {
          enable = true;
          users = {
            quentin.configPath = ./quentin.nix;
          };
        };
        games = {
          steam.enable = true;
          users = [ "quentin" ]; # Allowed user for gamemode
          lsfg.enable = false;
          heroic.enable = false;
          lutris.enable = false;
          umu.enable = false;

          gamescopeSession = {
            enable = true;
            screen = {
              width = 1920;
              height = 1080;
            };
          };
        };
      };
    };

    users.users."elise"= {
      isNormalUser = true;
      initialPassword = "1234";
      description = "Elise Horgues";
      extraGroups = [ "networkmanager" ];
    };
}
