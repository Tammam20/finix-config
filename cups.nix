{
  pkgs,
  #lib,
  ...
}:
let
  /*
    format = pkgs.formats.keyValue {
      listsAsDuplicateKeys = true;
      mkKeyValue = lib.generators.mkKeyValueDefault { } " ";
    };
  */

  # Merge CUPS outputs + filters + drivers into one ServerBin tree
  bindir = pkgs.buildEnv {
    name = "cups-progs";
    paths = [
      pkgs.cups
      pkgs.libcupsfilters
      pkgs.cups-filters
      pkgs.ghostscript
      pkgs.canon-capt
    ];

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
          DocumentRoot ${pkgs.cups}/share/doc/cups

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
      	  '';

in
{

  # boot.blacklistedKernelModules = [ "usblp" ];
  environment.etc."modprobe.d/usblp.conf".text = ''
    blacklist usblp
  '';

  /*
    providers.devices.mdev.rules = lib.mkBefore ''
      -SUBSYSTEM=usb;DEVTYPE=usb_device;.* root:root 0660 @${chgrpPrinter}
    '';
  */

  providers.devices.udev.packages = [
    pkgs.cups
    pkgs.libcupsfilters
    pkgs.cups-filters
    pkgs.ghostscript
    pkgs.canon-capt
  ];

  environment.systemPackages = [ pkgs.cups ];

  finit.services.cups = {
    description = "CUPS printing daemon";
    conditions = "service/syslogd/ready";
    command = "${pkgs.cups}/sbin/cupsd -f -c /etc/cups/cupsd.conf -s /etc/cups/cups-files.conf";
    log = true;
  };

  finit.tmpfiles.rules = [
    "d /etc/cups 0755 root lp"
    "d /run/cups 0755 root lp"
    "d /var/cache/cups 0700 root lp"
    "d /var/lib/cups 0755 root lp"
    "d /var/spool/cups 0700 root lp"
    "d /var/spool/cups/tmp 0700 root lp"

    # place default cupsd.conf only if one doesn't already exist
    "C /etc/cups/cupsd.conf - - - - ${defaultCupsdConf}"
    "C /etc/cups/cups-files.conf - - - - ${defaultCupsFilesConf}"
    "f /etc/cups/snmp.conf - - - - Address @LOCAL"
    "f /etc/cups/client.conf"
  ];

  users.users.cups = { };

  users.groups.lpadmin = { };
  users.groups.lp = {
    members = [ "cups" ];
  };

  # the module needs `pkgs` in its arguments
  security.pam.services.cups.text = ''
    auth     required ${pkgs.pam}/lib/security/pam_unix.so
    account  required ${pkgs.pam}/lib/security/pam_unix.so
    password required ${pkgs.pam}/lib/security/pam_unix.so
    session  required ${pkgs.pam}/lib/security/pam_unix.so
  '';

}
