{
  description = "Ilari's Finix config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    finix.url = "github:finix-community/finix";
    community-modules.url = "github:finix-community/community-modules";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, nixpkgs, finix, home-manager, ... }:
    let
      mkHost =
        { dir, system }:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ # todo(ilari): remove when community-modules' home-manager module has a source override
              (_final: prev: {
                home-manager = prev.home-manager.overrideAttrs {
                  src = home-manager;
                };
              })
            ];
            config.allowUnfreePredicate =
              pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "intellij-idea"
                "intellij-idea-with-plugins"
                "webstorm"
                "rust-rover"
                "claude-code"
                "agy-cli"
                "nvidia-x11"
                "nvidia-kernel-modules"
              ];
          };
        in
        finix.lib.finixSystem {
          inherit (pkgs) lib;

          specialArgs = {
            inherit inputs;
            modulesPath = "${nixpkgs}/nixos/modules";
          };

          modules = [
            { nixpkgs.pkgs = pkgs; }
            ./contract/capabilities.nix
            ./contract/system.nix
            ./contract/display.nix
            ./contract/grants.nix
            ./contract/secrets.nix
            ./contract/network.nix
            ./contract/login-session.nix
            ./contract/audio.nix
            ./contract/greeter.nix
            ./contract/screen-lock.nix
            ./contract/seat.nix
            ./contract/power.nix
            ./contract/privilege.nix
            ./contract/boot.nix
            dir
          ];
        };
    in
    {
      nixosConfigurations = {
        qemulaattori = mkHost {
          dir = ./hosts/qemulaattori;
          system = "x86_64-linux";
        };
        kuutar = mkHost {
          dir = ./hosts/kuutar;
          system = "x86_64-linux";
        };
        loviatar = mkHost {
          dir = ./hosts/loviatar;
          system = "x86_64-linux";
        };
        kivutar = mkHost {
          dir = ./hosts/kivutar;
          system = "x86_64-linux";
        };
      };
    };
}
