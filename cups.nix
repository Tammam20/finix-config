{
  pkgs,
  lib,
  ...
}:

  format = pkgs.formats.keyValue {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault { } " ";
  };

  # chgrp USB devices that have a printer interface (class 07)
  chgrpPrinter = pkgs.writeShellScript "mdevd-chgrp-printer" ''
    for iface in /sys/$DEVPATH/*/bInterfaceClass; do
      [ -f "$iface" ] && read cls < "$iface" && [ "$cls" = "07" ] && chgrp ${cfg.group} /dev/$MDEV && exit 0
    done
  '';

  # Merge CUPS outputs + filters + drivers into one ServerBin tree
  bindir = pkgs.buildEnv {
    name = "cups-progs";
    paths = [
      package.out
      pkgs.libcupsfilters
      pkgs.cups-filters
      pkgs.ghostscript
      pkgs.canon-capt
    ]
    ++ drivers;
    pathsToLink = [
      "/lib"
      "/share/cups"
      "/bin"
    ];
    ignoreCollisions = true;
  };

  # Default cupsd.conf — only placed if /etc/cups/cupsd.conf doesn't exist
  defaultCupsdConf = pkgs.writeText "cupsd.conf" ''
    LogLevel info
    Listen localhost:631
    Listen /run/cups/cups.sock
    WebInterface Yes
    DefaultAuthType Basic

    <Location />
      Order allow,deny
      Allow all
    </Location>
    <Location /admin>
      Order allow,deny
      Allow all
    </Location>
    <Location /admin/conf>
      Order allow,deny
      Allow all
    </Location>
  '';

  # Default cupsd.conf — only placed if /etc/cups/cups-files.conf doesn't exist
  defaultCupsFilesConf = pkgs.writeText "cups-files.conf" ''
    	  SystemGroup root wheel lpadmin

          ServerBin ${bindir}/lib/cups
          DataDir ${bindir}/share/cups
          DocumentRoot ${cfg.package.out}/share/doc/cups

          AccessLog syslog
          ErrorLog syslog
          PageLog syslog

          SetEnv PATH /var/lib/cups/path/lib/cups/filter:/var/lib/cups/path/bin

          # User and group used to run external programs, including
          # those that actually send the job to the printer.  Note that
          # Udev sets the group of printer devices to `lp', so we want
          # these programs to run as `lp' as well.
          User cups
          Group lp

          ${cfg.extraFilesConf}
      	  '';

in
{

  # boot.blacklistedKernelModules = [ "usblp" ];
  environment.etc."modprobe.d/usblp.conf".text = ''
    blacklist usblp
  '';

 /* providers.devices.mdev.rules = lib.mkBefore ''
    -SUBSYSTEM=usb;DEVTYPE=usb_device;.* root:root 0660 @${chgrpPrinter}
  '';*/

  providers.devices.udev.packages = ;

  environment.systemPackages = [ package.out ];

  finit.services.cups = {
    description = "CUPS printing daemon";
    conditions = "service/syslogd/ready";
    command = "${cfg.package.out}/sbin/cupsd -f -c /etc/cups/cupsd.conf -s /etc/cups-files.conf";
    log = true;
  };

  finit.tmpfiles.rules = [
    "d /etc/cups 0755 root ${cfg.group}"
    "d /run/cups 0755 root ${cfg.group}"
    "d /var/cache/cups 0700 root ${cfg.group}"
    "d /var/lib/cups 0755 root ${cfg.group}"
    "d /var/spool/cups 0700 root ${cfg.group}"
    "d /var/spool/cups/tmp 0700 root ${cfg.group}"

    # place default cupsd.conf only if one doesn't already exist
    "C /etc/cups/cupsd.conf - - - - ${defaultCupsdConf}"
    "C /etc/cups/cupsd.conf - - - - ${defaultCupsFilesConf}"
    "f /etc/cups/snmp.conf - - - - Address @LOCAL"
    "f /etc/cups/client.conf"
  ];

  users.users.cups = {};

  users.groups.lpadmin = { };
  users.groups.lp = { };

}
