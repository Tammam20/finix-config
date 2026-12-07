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
    # /etc/bashrc: system-wide configuration for interactive bash shells.

    # We are not always an interactive shell.
    if [ -n "$PS1" ]; then
      # Check the window size after every command.
      shopt -s checkwinsize

      # Disable hashing (i.e. caching) of command lookups.
      set +h

      # Provide a nice prompt if the terminal supports it.
      if [ "$TERM" != "dumb" ] || [ -n "$INSIDE_EMACS" ]; then
        PROMPT_COLOR="1;31m"
        ((UID)) && PROMPT_COLOR="1;32m"
        if [ -n "$INSIDE_EMACS" ]; then
          # Emacs term mode doesn't support xterm title escape sequence (\e]0;)
          PS1="\n\[\033[$PROMPT_COLOR\][\u@\h:\w]\\$\[\033[0m\] "
        else
          PS1="\n\[\033[$PROMPT_COLOR\][\[\e]0;\u@\h: \w\a\]\u@\h:\w]\\$\[\033[0m\] "
        fi
        if test "$TERM" = "xterm"; then
          PS1="\[\033]2;\h:\u:\w\007\]$PS1"
        fi
      fi

      if command -v dircolors >/dev/null; then
        eval "$(dircolors -b)"
      fi

      alias ls='ls --color=auto
      exec /run/current-system/sw/share/bash-completion/bash_completion
      exec /run/current-system/sw/bin/gnome-keyring-daemon --start  >/dev/null 2>&1'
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
  ];

  environment.variables.MANPATH = "/run/current-system/sw/share/man";
}
