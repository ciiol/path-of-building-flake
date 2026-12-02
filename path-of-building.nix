{ pkgs, game }:

let
  sources = {
    poe1 = {
      pname = "path-of-building";
      repo = "PathOfBuilding";
      version = "2.69.0";
      sha256 = "1nw0sg3zbrf6ngybwxxvibqn1mh1np6aip9rqrqiy2lvp8qq6n22";
      patches = [ ];
    };
    poe2 = {
      pname = "path-of-building-poe2";
      repo = "PathOfBuilding-PoE2";
      version = "0.23.1";
      sha256 = "0qw6f0k526x2xqhl98fyhd24lx0mjwpqka9dbk0jzc4i4qfcbdgw";
      patches = [
        # PoB2 caches currency rates in the directory above its scripts, which
        # is in the read-only Nix store.
        ./patches/pob2-currency-cache-user-path.patch
      ];
    };
  };
  source = sources.${game};
in
pkgs.stdenv.mkDerivation {
  inherit (source) pname version;
  outputs = [
    "out"
    "env"
  ];

  src = fetchTarball {
    url = "https://github.com/PathOfBuildingCommunity/${source.repo}/archive/refs/tags/v${source.version}.tar.gz";
    inherit (source) sha256;
  };
  patches = [ ./patches/pob-stop-updates.patch ] ++ source.patches;

  # The rusty-path-of-building argument that selects this game.
  passthru = { inherit game; };

  installPhase = ''
    mkdir -p $out/runtime
    cp -r runtime/lua/ $out/runtime/lua
    cp -r spec/ $out/spec
    cp -r src/ $out/src

    cp changelog.txt help.txt $out/src
    touch $out/installed.cfg

    cat >$out/manifest.xml <<EOL
    <?xml version='1.0' encoding='UTF-8'?>
    <PoBVersion>
      <Version number="${source.version}" branch="release" platform="nix"/>
    </PoBVersion>
    EOL

    cat >$env <<EOL
    export LUA_PATH='$out/runtime/lua/?.lua;$out/runtime/lua/?/init.lua;$out/src/?.lua'
    export LUA_CPATH=
    EOL
  '';
}
