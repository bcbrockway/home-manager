{
  description = "My Home Manager config";
  inputs = {
    nixpkgs.url = "nixpkgs/release-26.05";
    nixpkgs-unstable.url = "nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rose-pine-hyprcursor = {
      url = "github:ndom91/rose-pine-hyprcursor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # XCursor fallback theme (used by GTK and any app without hyprcursor support).
    breezex-dark = {
      url = "https://github.com/ful1e5/BreezeX_Cursor/releases/download/v2.0.1/BreezeX-Dark.tar.xz";
      flake = false;
    };
  };

  outputs =
    { nixpkgs
    , nixpkgs-unstable
    , home-manager
    , rose-pine-hyprcursor
    , breezex-dark
    , ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          (final: _prev: {
            ubuntu-font-family = final.callPackage ./pkgs/ubuntu-font-family.nix { };
          })
        ];
      };
      latest = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      homeConfigurations = {
        bbrockway = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./work-laptop.nix ];
          extraSpecialArgs = {
            inherit latest;
            rosePineHyprcursor = rose-pine-hyprcursor.packages.${system}.default;
            breezexDark = breezex-dark;
          };
        };
        vagrant = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./vagrant.nix ];
          extraSpecialArgs = {
            inherit latest;
          };
        };
      };
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixpkgs-fmt;
    };
}
