{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  rusty-path-of-building,
  game,
}:

let
  sources = {
    poe1 = {
      pname = "path-of-building";
      desktopName = "Path of Building";
      description = "Offline build planner for Path of Exile";
      urlScheme = "pob";
      windowAppId = "rusty-path-of-building-1";
      repo = "PathOfBuilding";
      version = "2.69.1";
      hash = "sha256-tZG4raBbe4VJTnpGC64L86y8I3CkkXh+rxZKxJuxv3E=";
      patches = [ ];
    };
    poe2 = {
      pname = "path-of-building-poe2";
      desktopName = "Path of Building 2";
      description = "Offline build planner for Path of Exile 2";
      urlScheme = "pob2";
      windowAppId = "rusty-path-of-building-2";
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

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      # Desktop environments match a window to its .desktop file by the
      # window's app ID, which rusty-path-of-building sets per game.
      name = source.windowAppId;
      inherit (source) desktopName;
      comment = source.description;
      exec = "${source.pname} %u";
      icon = source.pname;
      categories = [ "Game" ];
      keywords = [
        "poe"
        "pob"
      ];
      mimeTypes = [ "x-scheme-handler/${source.urlScheme}" ];
      startupWMClass = source.windowAppId;
    })
  ];

  installPhase = ''
    runHook preInstall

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

    icons=share/icons/hicolor/256x256/apps
    install -Dm444 ${rusty-path-of-building}/$icons/rusty-path-of-building.png \
      $out/$icons/${source.pname}.png

    runHook postInstall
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
