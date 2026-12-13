# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

let
  unstable = import (builtins.fetchTarball
    "https://github.com/NixOS/nixpkgs/tarball/nixos-unstable")
    { config = config.nixpkgs.config; };
in {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./organice.nix
    ./wow.nix
    ./sway.nix
    ./etherpad.nix
    ./github-copilot-cli.nix
    <agenix/modules/age.nix>
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

# TODO do I still need this? seems no longer supported
#  systemd.sleep.extraConfig = ''
#    MemorySleepMode=s2idle
#  '';

  services.xserver.displayManager.setupCommands = ''
      LEFT='DP-1'
      RIGHT='eDP-1'
      ${pkgs.xorg.xrandr}/bin/xrandr --output $LEFT --rotate normal --left-of $RIGHT --output $RIGHT
  '';

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  services.blueman.enable = true;

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver = {
    enable = true;
    displayManager = {
      gdm = {
        enable = true;
      };
      defaultSession = "none+i3";
    };
    desktopManager = {
      xterm.enable = false;
      gnome.enable = true;
    };
    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        polybar
        i3status
        i3blocks
        rofi
	lm_sensors
      ];
    };
  };

  programs.i3lock.enable = true; # default i3 screen locker

#  nixpkgs.config = {
#    packageOverrides = pkgs: rec {
#      polybar = pkgs.polybar.override {
#        i3Support = true;
#      };
#    };
#  };

  environment.sessionVariables = rec {
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
    DEFAULT_BROWSER = "${pkgs.brave}/bin/brave";

    # Not officially in the specification
    XDG_BIN_HOME = "$HOME/.local/bin";
    PATH = [
      "${XDG_BIN_HOME}"
    ];
  };

  # Enable the GNOME Desktop Environment.
  # Use GNOME login manager. TODO see if this is causing performance issues with i3
  # services.displayManager.gdm.enable = false;
  # only run GNOME when it's chosen.
  # services.desktopManager.gnome.enable = false;
  # TODO run GNOME keyring for ssh connections (not done by default outside of GNOME)

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # graphics stuff
  services.xserver.videoDrivers = [ "modesetting" ];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt # For NixOS 24.05 and newer
      intel-compute-runtime
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  hardware.enableRedistributableFirmware = true;
  boot.kernelParams = [ "i915.enable_guc=3" ];

  # use 'xe' kernel module for newer Intel (panther lake).
  boot.initrd.kernelModules = [
    "i915"
    "xe"
  ];

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.bashbunni = {
    isNormalUser = true;
    home = "/home/bashbunni";
    description = "bashbunni";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "users"
    ];
    shell = pkgs.fish;
  };

  users.users.monadmae = {
    isNormalUser = true;
    home = "/home/monadmae";
    description = "monadmae";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "users"
    ];
    shell = pkgs.fish;
  };

  # Enable automatic login for the user.
  services.xserver.displayManager.autoLogin.enable = false;
  services.xserver.displayManager.autoLogin.user = "bashbunni";

  # Workaround for GNOME autologin: https://github.com/NixOS/nixpkgs/issues/103746#issuecomment-945091229
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # Install firefox.
  programs = {
    firefox.enable = true;
    fish.enable = true;
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    packageOverrides = pkgs: {
      unstable = import <nixos-unstable> {
        config = config.nixpkgs.config;
      };
    };
    permittedInsecurePackages = [
      "broadcom-sta-6.30.223.271-57-6.12.41"
    ];
  };

  # Use emacs overlay. Required for Emacs 28+.
  # Use a commit SHA for a specific commit to prevent overlay rebuild every time (can be very long).
  nixpkgs.overlays = [
    (import (
      builtins.fetchTarball {
        url = "https://github.com/nix-community/emacs-overlay/archive/eca2de8faf1df816fe4f342c7dfb5ca5381d4ca1.tar.gz";
      }
    ))
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    wget
    git
    vim
    stow
    ripgrep
    discord
    brave
    chromium
    kitty
    fish
    emacs
    rofi
    yubikey-agent
    keepassxc
    xss-lock
    pkgs.networkmanagerapplet
    playerctl
    pavucontrol
    lolcat
    xorg.xkill
    xclip
    coreutils
    element-web
    zed-editor
    bluez
    docker_29
    # emacs deps
    # make packages available to emacsclient (see nixos wiki's emacs docs)
    emacsPackages.pbcopy
    emacsPackages.vterm
    emacsPackages.org-present
    emacsPackages.calfw-org
    # etherpad
    emacsPackages.etherpad
    unstable.etherpad-lite
    (pkgs.callPackage <agenix/pkgs/agenix.nix> {}) # secret encryptpion for nix
    pkgs.compose2nix
    libvterm
    libtool
    gcc
    glibc
    libcxx
    gdb
    cmake
    gnumake
    libgcc
    pam_u2f
    ispell
    brightnessctl
    tailscale
    dunst # notifications
    # language servers
    gopls
    haskell-language-server
    # rust stuff
    jetbrains.rust-rover
    rustup
    lldb
    plantuml
    # languages
    go
    # yak shaving
    greetd
    tuigreet
    lxappearance # customize i3 without changing config
    autorandr # auto select a display configuration based on connected devices.
    # update bios as needed
    fwupd
    # content
    kdePackages.kdenlive
    davinci-resolve
    obs-studio
    # gaming/modding
    steam
    dotnet-sdk
    # drivers
    mesa # graphics drivers
    framework-tool
    # remote desktop
    parsec-bin
    moonlight-qt # open source option; works with TailScale
  ];


  # Docker; using podman instead for container2nix
  virtualisation.docker.enable = false;
  virtualisation.podman.dockerCompat = true;
  virtualisation.podman.enable = true;

  # Steam config
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };
  
  fonts = {
    packages = with pkgs; [
      nerd-fonts.terminess-ttf
      nerd-fonts.blex-mono
      ibm-plex
      openmoji-color
    ];
    fontconfig = {
      defaultFonts = {
        sansSerif = [ "IBM Plex Sans" ];
        serif = [ "IBM Plex Serif" ];
        monospace = [ "Terminess Nerd Font" ];
        emoji = [ "OpenMoji Color" ];
      };
    };
    enableDefaultFonts = true;
  };
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  services.tailscale = {
    enable = true;
  };

  # enable firmware update manager daemon.
  services.fwupd.enable = true;
  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
  nix.extraOptions = ''
    experimental-features = nix-command flakes 
  '';

  # Yubikey for sudo
  security.pam.services = {
    sudo = {
      u2fAuth = true;
    };
  };

  # Required for Polkit and D-Bus permissions
  #  security.polkit.enable = true;

  # SSH Stuff
  age.identityPaths = [ "/home/bashbunni/.ssh/id_ed25519" "/var/lib/persistent/host" ];

  age.secrets.etherpad = { 
    file = "/home/bashbunni/secrets/etherpad.age";
    owner = "root";
    group = "users";
    mode = "0440";
  };
}


# Notes
# libvpl # for extended graphics support; broke xrandr for me...
