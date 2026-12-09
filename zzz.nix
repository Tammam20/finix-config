{
  config,
  pkgs,
  inputs,
  modules,
  lib,
  ...
}:

{
  # install acpid and zzz
  services.acpid.enable = true;
  programs.zzz.enable = true;

  # configuration for acpid
  services.acpid.handlers = {
    sleepOnLidClose.enable = true;
    sleepOnLidClose.action = "/run/current-system/sw/bin/zzz";
    sleepOnLidClose.event = "button/lid LID close";
  };

  services.acpid.handlers = {
    powerOffOnPowerPress.enable = true;
    powerOffOnPowerPress.action = "/run/current-system/sw/bin/poweroff";
    powerOffOnPowerPress.event = "button/power";
  };

  # configuration for acpid
  services.acpid.handlers = {
    sleepOnButtonPress.enable = true;
    sleepOnButtonPress.action = "/run/current-system/sw/bin/zzz";
    sleepOnButtonPress.event = "button/sleep.*";
  };

  # no password for running poweroff/reboot/zzz/ZZZ with sudo!
  providers.privileges.rules = [
    {
      command = "/run/current-system/sw/bin/poweroff";
      groups = [ config.services.seatd.group ];
      runAs = "root";
      requirePassword = false;
    }

    {
      command = "/run/current-system/sw/bin/reboot";
      groups = [ config.services.seatd.group ];
      runAs = "root";
      requirePassword = false;
    }

    {
      command = "/run/current-system/sw/bin/zzz";
      groups = [ config.services.seatd.group ];
      runAs = "root";
      requirePassword = false;
    }

    {
      command = "/run/current-system/sw/bin/ZZZ";
      groups = [ config.services.seatd.group ];
      runAs = "root";
      requirePassword = false;
    }
  ];
}
