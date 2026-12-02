{
  stdenv,
  fetchFromGitHub,
  game,
}:

let
  sources = {
    poe1 = {
      pname = "path-of-building";
      repo = "PathOfBuilding";
      version = "2.69.0";
      hash = "sha256-QliDMbqbCh9xxjndqMy1AdZg8Yq7d778s8bl9cfTgNs=";
      patches = [ ];
    };
    poe2 = {
      pname = "path-of-building-poe2";
      repo = "PathOfBuilding-PoE2";
      version = "0.23.1";
      hash = "sha256-/LXFHCaRsC/BXC2piS+XFXRKRIPeoUQh7qIbUSZwhmM=";
      patches = [
        # PoB2 caches currency rates in the directory above its scripts, which
        # is in the read-only Nix store.
        ./patches/pob2-currency-cache-user-path.patch
      ];
    };
  };
  source = sources.${game};
in
stdenv.mkDerivation {
  inherit (source) pname version;
  outputs = [
    "out"
    "env"
  ];

  src = fetchFromGitHub {
    owner = "PathOfBuildingCommunity";
    inherit (source) repo hash;
    tag = "v${source.version}";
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
