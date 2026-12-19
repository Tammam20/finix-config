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
    dhcpcd.enable = true;

    avahi.enable = true;

    nftables.enable = true;

    iwd.enable = true;

    bluetooth.enable = true;
    bluetooth.settings.Policy.AutoEnable = false;

    # printing
    cups.enable = true;
    cups.drivers = [ pkgs.canon-capt ];
    cups.settings.SystemGroup = [
      "wheel"
      "lpadmin"
      "root"
    ];
    cups.settings = ''
      SystemGroup root wheel lpadmin

      ServerBin ${bindir}/lib/cups
      DataDir ${bindir}/share/cups
      DocumentRoot ${cups.out}/share/doc/cups

      AccessLog syslog
      ErrorLog syslog
      PageLog syslog

      TempDir ${cfg.tempDir}

      SetEnv PATH /var/lib/cups/path/lib/cups/filter:/var/lib/cups/path/bin

      # User and group used to run external programs, including
      # those that actually send the job to the printer.  Note that
      # Udev sets the group of printer devices to `lp', so we want
      # these programs to run as `lp' as well.
      User cups
      Group lp

      ${cfg.extraFilesConf}
    '';
    # vpn
    cloudflare-warp.enable = true;

  };

  # Set your time zone.
  time.timeZone = "Asia/Baghdad";

  # firewall configuration
  providers.firewall.allowedTCPPorts = [
    # 22
  ];
  providers.firewall.allowedUDPPorts = [
    5353
    1900
    2310
  ];

  providers.firewall.allowedTCPPortRanges = [
    {
      from = 8008;
      to = 8009;
    }
  ];

  providers.firewall.allowedUDPPortRanges = [
    {
      from = 32768;
      to = 65535;
    }
  ];
}
