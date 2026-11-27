# rofi.nix imported by my configuration.nix
{ pkgs, ... };

environment.systemPackages = with pkgs; [
  rofi
]

programs.rofi = {
  enable = true;
  font = "Terminess Nerd Font";
  package = pkgs.rofi;
};
