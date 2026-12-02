{
  description = "Path Of Building - Offline build planner for Path of Exile and Path of Exile 2.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      perSystem = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          rpob = packages: pkgs.lib.getExe packages.rusty-path-of-building;
          # rusty-path-of-building runs the PoB found in the current directory
          # and skips its own download of PoB.
          launcher =
            packages: pob:
            pkgs.writeShellScript "launcher" ''
              set -e
              cd ${pob.out}
              source ${pob.env}
              exec ${rpob packages} ${pob.game} "$@"
            '';
          path-of-building = game: (import ./path-of-building.nix) { inherit pkgs game; };
        in
        rec {
          packages = {
            rusty-path-of-building = (import ./rusty-path-of-building.nix) { inherit pkgs; };
            path-of-building = path-of-building "poe1";
            path-of-building-poe2 = path-of-building "poe2";
            default = packages.path-of-building;
          };

          apps = {
            default = apps.path-of-building;
            path-of-building = {
              type = "app";
              program = "${launcher packages packages.path-of-building}";
            };
            path-of-building-poe2 = {
              type = "app";
              program = "${launcher packages packages.path-of-building-poe2}";
            };
            rusty-path-of-building = {
              type = "app";
              program = rpob packages;
            };
          };
        }
      );
    in
    {
      packages = nixpkgs.lib.mapAttrs (_: outputs: outputs.packages) perSystem;
      apps = nixpkgs.lib.mapAttrs (_: outputs: outputs.apps) perSystem;
    };
}
