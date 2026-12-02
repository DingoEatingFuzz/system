# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  pkgs,
  local,
  system,
  ...
}:
let
  nomad = local.packages.${system}.nomad;
  cni = import ./../../lib/cni.nix { inherit pkgs; };
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Don't let systemd hang reboots
  systemd.settings.Manager = {
    RebootWatchdogSec = "10s";
  };

  systemd.tmpfiles.settings = {
    nomad = {
      "/opt/immich/cache" = {
        d.mode = "0777";
      };
      "/opt/immich/upload" = {
        d.mode = "0777";
      };
      "/opt/immich/postgres" = {
        d.mode = "0777";
      };
      "/opt/caddy/data_ts" = {
        d.mode = "0777";
      };
      "/opt/caddy/data_lan" = {
        d.mode = "0777";
      };
      "/opt/tailscale/state/immich" = {
        d.mode = "0777";
      };
      "/opt/homeassistant/config" = {
        d.mode = "0777";
      };
      "/opt/zwave/store" = {
        d.mode = "0777";
      };
    };
  };

  networking.hostName = "olares"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  system.activationScripts = {
    # CNI networking
    cniDirs = cni.activation;
    # Nomad expects standard filesystem things sometimes
    fhsDirs = ''
      mkdir -p /usr/bin
      for p in ${pkgs.git}/bin/*; do
        ln -sf $p /usr/bin
      done
    '';
  };

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  virtualisation = {
    docker.enable = true;
    docker.package = pkgs.docker_29;
    podman.enable = true;
    libvirtd.enable = true;
    libvirtd.qemu = {
      swtpm.enable = true;
    };
    spiceUSBRedirection.enable = true;
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages =
    with pkgs;
    [
      cni-plugins
      vim
      git
      gnumake
      wget
      _1password-cli
    ]
    ++ [ nomad ];

  services.tailscale = {
    enable = true;
    package = pkgs.tailscale;
  };

  nixpkgs.config.allowUnfree = true;

  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  systemd.services.nomad = local.nomad.service {
    inherit system;
    package = nomad;
    pkgs = pkgs;
    config = "server";
  };

  # GPU settings
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [
    "nvidia"
    "modesetting"
  ];
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    nvidiaSettings = true;

    prime = {
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:2:0:0";

      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };
  hardware.nvidia-container-toolkit.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
