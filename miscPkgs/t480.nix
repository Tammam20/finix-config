{
  config,
  pkgs,
  inputs,
  localPackages,
  modules,
  lib,
  ...
}:

{
  environment.systemPackages = [
    #pkgs.undervolt
    pkgs.kicad
  ];

}
