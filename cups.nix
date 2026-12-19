{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.cups;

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
      cfg.package.out
      pkgs.libcupsfilters
      pkgs.cups-filters
      pkgs.ghostscript
    ]
    ++ cfg.drivers;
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

  # Default cupsd.conf — only placed if /etc/cups/cupsd.conf doesn't exist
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
  options.services.cups = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.cups;
    };
    drivers = lib.mkOption {
      type = with lib.types; listOf package;
      default = [ ];
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "cups";
      description = ''
        User account under which `cups` executes external programs.

        ::: {.note}
        If left as the default value this user will automatically be created
        on system activation, otherwise you are responsible for
        ensuring the user exists before the `cups` service starts.
        :::
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "lp";
      description = ''
        Group account under which `cups` executes external programs.

        ::: {.note}
        If left as the default value this group will automatically be created
        on system activation, otherwise you are responsible for
        ensuring the group exists before the `cups` service starts.
        :::
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.cups.settings = {
      SetEnv.PATH = "${bindir}/lib/cups/filter:${bindir}/bin";

      User = lib.mkForce cfg.user;
      Group = lib.mkForce cfg.group;
    };

    # boot.blacklistedKernelModules = [ "usblp" ];
    environment.etc."modprobe.d/usblp.conf".text = ''
      blacklist usblp
    '';

    providers.devices.mdev.rules = lib.mkBefore ''
      -SUBSYSTEM=usb;DEVTYPE=usb_device;.* root:root 0660 @${chgrpPrinter}
    '';

    providers.devices.udev.packages = cfg.drivers;

    environment.systemPackages = [ cfg.package.out ];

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

    users.users = lib.optionalAttrs (cfg.user == "cups") {
      cups = {
        inherit (cfg) group;

        description = "CUPS printing services";
      };
    };

    users.groups.lpadmin = { };
    users.groups.lp = lib.mkIf (cfg.group == "lp") { };
  };
}
