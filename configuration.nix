{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    # inputs.frepo.nixosModules.sylvaris
    inputs.sylvaris.nixosModules.sylvaris
    inputs.vice.nixosModules.default

    ./Modules/desktop/hyprland.nix
    ./Modules/desktop/sway.nix
    ./Modules/desktop/niri.nix
    ./Modules/desktop/gaming.nix
    ./Modules/desktop/packages.nix
    ./Modules/desktop/waydroid.nix

    ./Modules/system/boot.nix
    ./Modules/system/hardware.nix
    ./Modules/system/mount.nix
    ./Modules/system/network.nix
    ./Modules/system/rules.nix
    ./Modules/system/users.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.allow-dirty-locks = true;
  nix.settings.warn-dirty = false;

  programs.nh = {
    enable = true;
    flake = "/home/naxce/NixOS";
  };

  programs.sylvaris.cameraSwitch.enable = true;
  programs.sylvaris.fileChooser.enable = true;
  programs.sylvaris.vaults.enable = true;
  programs.sylvaris.bootScreen = {
    enable = true;
    colors = {
      base = "#16070D";
      surface = "#2A101B";
      text = "#FFE8EF";
      textSoft = "#F0BCCC";
      textDim = "#D08A9F";
      accent = "#9B1743";
      accentHi = "#D52B5C";
      danger = "#F05B65";
    };
  };

  services.vice.enable = true;
  services.vice.package = pkgs.vice-clipper.overridePythonAttrs {
    pname = "vice";
    doCheck = false;
  };
  services.usbmuxd.enable = true;

  programs.sylvaris.greeter = {
    enable = true;
    user = "naxce";
    session = "hyprland";
    swayConfig = ''
      output eDP-1 disable
      output HDMI-A-2 disable
      output DP-6 mode 2560x1440@200.013Hz position 1920 0
      output DP-5 mode 1920x1080@179.964Hz position 0 500
      input * xkb_layout pl
    '';
    environment.WLR_NO_HARDWARE_CURSORS = "1";
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.problems.handlers.vice-clipper.buildPythonPackage-internal-unittestFlagsArray =
    "warn";
  system.stateVersion = "26.11";
}
