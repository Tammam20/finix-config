{
  config,
  pkgs,
  inputs,
  localPackages,
  modules,
  options,
  lib,
  ...
}:

{

  security.pam.environment = {
    # https://wiki.nixos.org/wiki/Accelerated_Video_Playback#Intel
    LIBVA_DRIVER_NAME.default = "iHD";
    # sets NIX_PATH env variable for ad hoc nix shells
    NIX_PATH.default = "nixpkgs=${pkgs.path}";

    QT_QPA_PLATFORMTHEME.default = "kde";
    QT_STYLE_OVERRIDE.default = "adwaita-dark";
  };

  environment.etc.set-environment.text = ''
    export PATH="/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:$PATH"
    export NIX_PATH="nixpkgs=${pkgs.path}"
  '';

  environment.etc.bashrc.text = ''
    . /run/current-system/sw/share/bash-completion/bash_completion    
  '';

  # shell fix  ln -sf ${pkgs.blesh}/share/blesh $out/share/blesh
  /*
    environment.extraSetup = ''

        		  '';
  */

  environment.pathsToLink = [
    "/share/man"
    "/etc/bash_completion.d"
    "/share/bash-completion"
  ];

  environment.variables.MANPATH = "/run/current-system/sw/share/man";

  # written by claude
  # the module needs `pkgs` in its arguments
  security.pam.services.cups.text = ''
    auth     required ${pkgs.pam}/lib/security/pam_unix.so
    account  required ${pkgs.pam}/lib/security/pam_unix.so
    password required ${pkgs.pam}/lib/security/pam_unix.so
    session  required ${pkgs.pam}/lib/security/pam_unix.so
  '';
}
