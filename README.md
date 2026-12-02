# Path Of Building Nix Flake

This repository provides a [Nix Flake](https://nixos.wiki/wiki/Flakes) for building and
running [Path Of Building](https://github.com/PathOfBuildingCommunity/PathOfBuilding) and
[Path of Building 2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) with
[Rusty Path of Building](https://github.com/meehl/rusty-path-of-building), a cross-platform
runtime for them.

## Usage

In Nix environment with [enabled flakes](https://nixos.wiki/wiki/Flakes#Enable_flakes), you
can run Path of Building (Path of Exile 1) with:

```sh
nix run github:ciiol/path-of-building-flake#path-of-building
```

and Path of Building 2 (Path of Exile 2) with:

```sh
nix run github:ciiol/path-of-building-flake#path-of-building-poe2
```

## Contributions and fixes

Contributions and fixes are welcome.
Feel free to open issues and submit pull requests.
