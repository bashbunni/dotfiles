# sway.nix imported by my configuration.nix
{ inputs, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    wayland
    sway # includes some default extra packages, check nix wiki for more info.
    ulauncher # A program launcher
    xdg-desktop-portal
    waybar
    wl-mirror
    wl-clipboard
    wlr-randr
    tuigreet
    pipewire # screen sharing
    mako # notification utility
    mawk
  ];

  programs.sway = {
    enable = true;
    package = pkgs.swayfx; # use swayfx package
    wrapperFeatures.gtk = true; # Needed for GTK apps to work.
    extraSessionCommands = ''
    export SDL_VIDEODRIVER = wayland
    export QT_QPA_PLATFORM = wayland
    export XDG_SESSION_TYPE = wayland 
    '';
  };

  # Waybar
  programs.waybar.enable = true;
  fonts.packages = with pkgs; [
    font-awesome_4
  ];

  # XWayland depends on this (already declared in configuration.nix) 
  # services.xserver.enable = true;
  # Required for Sway as per https://nixos.wiki/wiki/Sway
  security.polkit.enable = true;

  # Allow user to run swaylock ?? 
  # security.pam.services.swaylock = {};

  # Required for brightness and volume keys (accompanied by some sway config stuff)
  users.users.bashbunni.extraGroups = [ "video" ];
  # programs.light.enable = true; # in sway nixoswiki BUT is no longer maintained

  # Other basic settings
  networking.networkmanager.enable = true; # for internet
  services.blueman.enable = true; # for bluetooth

  # TODO do I need this?
  # Select between Gnome and Sway at Startup
  #  services.xserver.displayManager.sessionPackages = with pkgs; [ sway ];

  # Enables Gnome Keyring to store secrets for applications. 
  services.gnome.gnome-keyring.enable = true;

  # SCREEN SHARE
  # xdg portal + pipewire = screensharing
  xdg.portal = {
    enable = true; # Fix waybar not launching outside of dbus-run-session.
    wlr.enable = true;
  };
  # pipewire is neede for screen sharing for any wlroots-based compositor
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd sway";
        user = "greeter";
    };
  };  

  security.pam.services = {
    swaylock.enableGnomeKeyring = true;
  };
}
