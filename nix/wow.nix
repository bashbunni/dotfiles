{ config, pkgs, ... }:

let
  unstable = import (builtins.fetchTarball
    "https://github.com/NixOS/nixpkgs/tarball/nixos-unstable")
    { config = config.nixpkgs.config; };
in {

  # configuration.nix
  hardware.graphics.enable32Bit = true;
  
  # Optional, but recommended for gaming performance:
  programs.gamemode.enable = true;
   
  environment.systemPackages = [
    pkgs.wineWow64Packages.staging
    pkgs.winetricks
    unstable.protonplus
  ];
}
