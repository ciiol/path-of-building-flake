{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  rusty-path-of-building,
  game,
}:

let
  sources = {
    poe1 = {
      pname = "path-of-building";
      description = "Offline build planner for Path of Exile";
      repo = "PathOfBuilding";
      version = "2.69.0";
      hash = "sha256-QliDMbqbCh9xxjndqMy1AdZg8Yq7d778s8bl9cfTgNs=";
      patches = [ ];
    };
    poe2 = {
      pname = "path-of-building-poe2";
      description = "Offline build planner for Path of Exile 2";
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

  src = fetchFromGitHub {
    owner = "PathOfBuildingCommunity";
    inherit (source) repo hash;
    tag = "v${source.version}";
  };
  patches = [ ./patches/pob-stop-updates.patch ] ++ source.patches;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    pob=$out/share/${source.pname}
    mkdir -p $pob/runtime
    cp -r runtime/lua/ $pob/runtime/lua
    cp -r spec/ $pob/spec
    cp -r src/ $pob/src

    cp changelog.txt help.txt $pob/src
    touch $pob/installed.cfg

    cat >$pob/manifest.xml <<EOL
    <?xml version='1.0' encoding='UTF-8'?>
    <PoBVersion>
      <Version number="${source.version}" branch="release" platform="nix"/>
    </PoBVersion>
    EOL

    # rusty-path-of-building runs the PoB found in the current directory
    # and skips its own download of PoB.
    makeWrapper ${lib.getExe rusty-path-of-building} $out/bin/${source.pname} \
      --chdir $pob \
      --set LUA_PATH "$pob/runtime/lua/?.lua;$pob/runtime/lua/?/init.lua;$pob/src/?.lua" \
      --set LUA_CPATH "" \
      --add-flags ${game}
  '';

  meta = {
    inherit (source) description;
    homepage = "https://github.com/PathOfBuildingCommunity/${source.repo}";
    changelog = "https://github.com/PathOfBuildingCommunity/${source.repo}/blob/v${source.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      lgpl2Only # runtime/lua/base64.lua
    ];
    mainProgram = source.pname;
    inherit (rusty-path-of-building.meta) platforms;
  };
}
