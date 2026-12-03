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
let

  zshStartupNotes = ''
    # Note that generated /etc/zprofile and /etc/zshrc files do a lot of
    # non-standard setup to make zsh usable with no configuration by default.
    #
    # Which means that unless you explicitly meticulously override everything
    # generated, interactions between your ~/.zshrc and these files are likely
    # to be rather surprising.
    #
    # Note however, that you can disable loading of the generated /etc/zprofile
    # and /etc/zshrc (you can't disable loading of /etc/zshenv, but it is
    # designed to not set anything surprising) by setting `no_global_rcs` option
    # in ~/.zshenv:
    #
    #   echo setopt no_global_rcs >> ~/.zshenv
    #
    # See "STARTUP/SHUTDOWN FILES" section of zsh(1) for more info.
  '';

in

{

  security.pam.environment = {
    # https://wiki.nixos.org/wiki/Accelerated_Video_Playback#Intel
    LIBVA_DRIVER_NAME.default = "iHD";
    # sets NIX_PATH env variable for ad hoc nix shells
    NIX_PATH.default = "nixpkgs=${pkgs.path}";

    QT_QPA_PLATFORMTHEME.default = "gnome";
    QT_STYLE_OVERRIDE.default = "adwaita-dark";
  };

  environment.etc.set-environment.text = ''
    export PATH="/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:$PATH"
    export NIX_PATH="nixpkgs=${pkgs.path}"
  '';

  #if [ -z "''${__NIXOS_SET_ENVIRONMENT_DONE-}" ]; then
  #    . ${config.system.build.setEnvironment}
  #fi

  environment.etc.zshenv.text = ''
    # /etc/zshenv: DO NOT EDIT -- this file has been generated automatically.
    # This file is read for all shells.

    # Only execute this file once per shell.
    if [ -n "''${__ETC_ZSHENV_SOURCED-}" ]; then return; fi
    __ETC_ZSHENV_SOURCED=1


    HELPDIR="${pkgs.zsh}/share/zsh/$ZSH_VERSION/help"

    # Tell zsh how to find installed completions.
    for p in ''${(z)NIX_PROFILES}; do
              fpath=($p/share/zsh/site-functions $p/share/zsh/$ZSH_VERSION/functions $p/share/zsh/vendor-completions $fpath)
          done


    # Read system-wide modifications.
    if test -f /etc/zshenv.local; then
        . /etc/zshenv.local
    fi
  '';

  environment.etc.zprofile.text = ''
    # /etc/zprofile: DO NOT EDIT -- this file has been generated automatically.
    # This file is read for login shells.
    #
    ${zshStartupNotes}

    # Only execute this file once per shell.
    if [ -n "''${__ETC_ZPROFILE_SOURCED-}" ]; then return; fi
    __ETC_ZPROFILE_SOURCED=1


    # Read system-wide modifications.
    if test -f /etc/zprofile.local; then
        . /etc/zprofile.local
    fi
  '';

  environment.etc.zshrc.text = ''
    # /etc/zshrc: DO NOT EDIT -- this file has been generated automatically.
    # This file is read for interactive shells.
    #
    ${zshStartupNotes}

    # Only execute this file once per shell.
    if [ -n "$__ETC_ZSHRC_SOURCED" -o -n "$NOSYSZSHRC" ]; then return; fi
    __ETC_ZSHRC_SOURCED=1

    # Determine current fqdn hostname
    HOST=$(${lib.getExe pkgs.unixtools.hostname} --fqdn)

    # Configure sane keyboard defaults.
    . /etc/zinputrc

    # Extra colors for directory listings.
    eval "$(${pkgs.coreutils}/bin/dircolors -b)"

    # Enable compatibility with bash's completion system.
    autoload -U bashcompinit && bashcompinit


    # Disable some features to support TRAMP.
    if [ "$TERM" = dumb ]; then
        unsetopt zle prompt_cr prompt_subst
        unset RPS1 RPROMPT
        PS1='$ '
        PROMPT='$ '
    fi

    # Read system-wide modifications.
    if test -f /etc/zshrc.local; then
        . /etc/zshrc.local
    fi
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
    "/share/zsh"
  ];

  # Bug in nix flakes:
  # If we use `.source` here the path is garbage collected also we point to it with a symlink
  # see https://github.com/NixOS/nixpkgs/issues/132732
  environment.etc.zinputrc.text = builtins.readFile ./zinputrc;

  environment.variables.MANPATH = "/run/current-system/sw/share/man";

  environment.shells = [
    "/run/current-system/sw/bin/zsh"
    "${pkgs.zsh}/bin/zsh"
  ];

}
