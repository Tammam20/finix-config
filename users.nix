{
  config,
  pkgs,
  inputs,
  modules,
  lib,
  ...
}:

{
  users.users.tammam = {
    isNormalUser = true;
    description = "Tammam Faris";
    extraGroups = [
      "wheel"
      "video"
      config.services.seatd.group
      "audio"
      "input"
      "lpadmin"
    ];
    password = "$y$j9T$xGi7MwQ4ibnT7yMU0l4Xq/$aw2ymKFjLE/SQJ.LNmtFInUYdPRAzMa7wwkCLpCKOA7"; # pass=hh
    packages = with pkgs; [ ];
  };

  # additional audio
  users.groups.audio.gid = config.ids.gids.audio;

  # Allow passwordless printer admin for members of wheel group
  services.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
        if (action.id == "org.opensuse.cupspkhelper.mechanism.all-edit" &&
            subject.isInGroup("wheel")){
            return polkit.Result.YES;
        }
    });
  '';

}
