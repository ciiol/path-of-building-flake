{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  curl,
  luajit,
  zstd,
  openssl,
  libxkbcommon,
  vulkan-loader,
  wayland,
  libx11,
  libxcursor,
  libxi,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rusty-path-of-building";
  version = "0.3.6";

  src = fetchFromGitHub {
    owner = "meehl";
    repo = "rusty-path-of-building";
    tag = "v${finalAttrs.version}";
    hash = "sha256-g2dKUFE/MtkdopelWEZCtHMFKPGewiyL/B93lpyn7Hw=";
  };
  patches = [
    # Without this, PoB's user data would go to <script dir>/userdata, which is
    # in the read-only Nix store.
    ./patches/rpob-user-path.patch
  ];

  cargoHash = "sha256-5iqTH2trYH+w+ZuQOQ8ntSRP8SCnFts5YazwzJV2fUs=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    curl
    luajit
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ openssl ];

  postInstall = ''
    install -Dm444 assets/icon.png \
      $out/share/icons/hicolor/256x256/apps/rusty-path-of-building.png
  '';

  # winit and wgpu dlopen these at runtime.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/rusty-path-of-building \
      --add-rpath ${
        lib.makeLibraryPath [
          libxkbcommon
          vulkan-loader
          wayland
          libx11
          libxcursor
          libxi
        ]
      }
  '';

  meta = {
    description = "Cross-platform runtime for Path of Building";
    homepage = "https://github.com/meehl/rusty-path-of-building";
    changelog = "https://github.com/meehl/rusty-path-of-building/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      # Fonts from assets/fonts, which the binary embeds
      ofl # Liberation Sans
      bitstreamVera # Vera Mono
    ];
    mainProgram = "rusty-path-of-building";
  };
})
