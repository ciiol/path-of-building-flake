{
  description = "Path Of Building - Offline build planner for Path of Exile and Path of Exile 2.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          rusty-path-of-building = pkgs.callPackage ./rusty-path-of-building.nix { };
          pathOfBuilding =
            game:
            pkgs.callPackage ./path-of-building.nix {
              inherit game;
              # pkgs has its own rusty-path-of-building, without this flake's patch.
              inherit rusty-path-of-building;
            };
          path-of-building = pathOfBuilding "poe1";
        in
        {
          inherit rusty-path-of-building path-of-building;
          path-of-building-poe2 = pathOfBuilding "poe2";
          default = path-of-building;
        }
      );

      formatter = nixpkgs.lib.genAttrs systems (
        system: nixpkgs.legacyPackages.${system}.callPackage ./formatter.nix { }
      );

      checks = nixpkgs.lib.genAttrs systems (system: {
        formatting = self.formatter.${system}.check self;
      });
    };
}
