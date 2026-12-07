{
  config,
  pkgs,
  inputs,
  modules,
  lib,
  ...
}:

{

  services = {
    # dbus

    dbus.enable = true;
    dbus.packages = [
      pkgs.dconf
      pkgs.xfconf
      pkgs.thunar
      pkgs.at-spi2-core
      pkgs.tumbler
    ];

    # seatd and it's complements

    seatd.enable = true;

    upower.enable = true;

    polkit.enable = true;

    udev.enable = true;

    gvfs.enable = true;

    rtkit.enable = true;
    rtkit.extraGroups = [
      config.services.seatd.group
    ];

    #gardendevd.enable = true;

    # printing
    cups.enable = true;
    cups.drivers = [ pkgs.canon-capt ];

    # vpn
    cloudflare-warp.enable = true;

  };

  # packages with required configurations
  programs = {
    sudo.enable = true;
    fastfetch.enable = true;
    #fish.enable = true;
    micro.enable = true;
    micro.defaultEditor = true;
    nano.enable = true;
    nano.defaultEditor = false;
    bash.enable = true;
    sway.enable = true;
    #sway.package = pkgs.swayfx;
    #hyprland.enable = true;
    pmount.enable = true;
    seahorse.enable = true;
    gnome-keyring.enable = true;
    brightnessctl.enable = true;
    resolvconf.enable = true;

    # audio
    pipewire.enable = true;
    pipewire.jack.enable = true;
    pipewire.alsa.enable = true;
    pipewire.alsa.support32Bit = true;
    wireplumber.enable = true;
  };

  fonts = {
    fontconfig = {
      enable = true;
      defaultFonts = {
        #serif      = [ "Noto Serif" ];
        #sansSerif  = [ "Noto Sans" ];
        monospace = [ "JetBrainsMono Nerd Font Mono" ];
        #emoji      = [ "Noto Color Emoji" ];
      };
    };

    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      #symbola
    ];
  };

  xdg.autostart.enable = true;
  xdg.icons.enable = true;
  xdg.mime.enable = true;
  xdg.portal.enable = true;
  xdg.terminal-exec.enable = true;
  xdg.terminal-exec.settings = {
    default = [
      "foot.desktop"
    ];
  };
  xdg.portal.portals = [
    pkgs.xdg-desktop-portal-gtk
    pkgs.xdg-desktop-portal-wlr
  ];

}
