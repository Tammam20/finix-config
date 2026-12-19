{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nix.url = "https://flakehub.com/f/DeterminateSystems/nix-src/*";
    finix.url = "github:finix-community/finix?ref=main";
    community-modules.url = "github:finix-community/community-modules";
    #nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      finix,
      community-modules,
      # nix-cachyos-kernel,
      nix,
    }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";

        config.allowUnfree = true;
        overlays = [
          #    nix-cachyos-kernel.overlays.pinned
        ];
      };
      #localPackages = import ./pkgs/default.nix { pkgs = pkgs; };
    in
    {

      # finix (t480)
      nixosConfigurations.t480 = finix.lib.finixSystem {
        inherit (pkgs) lib;

        specialArgs = {
          #   inherit localPackages;
          inherit inputs;
        };

        modules = [
          ./boot/t480.nix
          ./gui.nix
          ./imports.nix
          ./defPkgs.nix
          ./miscMods.nix
          ./miscPkgs/t480.nix
          ./net.nix
          ./nix.nix
          ./pw/t480.nix
          ./shell.nix
          ./users.nix
          ./cups.nix
          #./validity.nix
          #./virt
          ./zzz.nix
          community-modules.nixosModules.fastfetch
          community-modules.nixosModules.cups
          community-modules.nixosModules.cloudflare-warp
          #community-modules.nixosModules.preservation
          { nixpkgs.pkgs = pkgs; }
        ];
      };

      # finix (x390)
      nixosConfigurations.x390 = finix.lib.finixSystem {
        inherit (pkgs) lib;

        specialArgs = {
          #   inherit localPackages;
          inherit inputs;
        };

        modules = [
          ./boot/x390.nix
          ./gui.nix
          ./imports.nix
          ./defPkgs.nix
          ./miscMods.nix
          ./miscPkgs/x390.nix
          ./net.nix
          ./nix.nix
          ./pw/x390.nix
          ./shell.nix
          ./users.nix
          ./cups.nix
          #./validity.nix
          #./virt
          ./zzz.nix
          community-modules.nixosModules.fastfetch
          #community-modules.nixosModules.cups
          community-modules.nixosModules.cloudflare-warp
          #community-modules.nixosModules.preservation
          { nixpkgs.pkgs = pkgs; }
        ];
      };

      /*
        packages.x86_64-linux.local = pkgs.buildEnv {
              name = "local";

              paths = [

              ];
            };
      */
    };
}
