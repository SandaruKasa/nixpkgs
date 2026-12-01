{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  pkg-config,
  buildPackages,
  cmake,
  kdePackages,
  wayland-scanner,
  cairo,
  pango,
  expat,
  fribidi,
  wayland,
  systemd,
  wayland-protocols,
  nlohmann_json,
  isocodes,
  xkeyboard_config,
  enchant,
  gdk-pixbuf,
  libGL,
  libuuid,
  libselinux,
  libxdmcp,
  libsepol,
  libxkbcommon,
  libthai,
  libdatrie,
  libxcb-keysyms,
  libxcb-util,
  libxcb-wm,
  xcb-imdkit,
  libxkbfile,
  nixosTests,
  gettext,
  librsvg,
  testers,
}:
let
  enDictVer = "20121020";
  enDict = fetchurl {
    url = "https://download.fcitx-im.org/data/en_dict-${enDictVer}.tar.gz";
    hash = "sha256-xEpdeEeSXuqeTS0EdI1ELNKN2SmaC1cu99kerE9abOs=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fcitx5";
  version = "5.1.23";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = finalAttrs.pname;
    tag = finalAttrs.version;
    hash = "sha256-5RDLAUqIOQiDt8CsMFXof8Y7F79Reyhpv7tcW57uw+Y=";
    fetchSubmodules = true;
  };

  prePatch = ''
    ln -s ${enDict} src/modules/spell/$(stripHash ${enDict})
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
    gettext
  ];

  buildInputs = [
    kdePackages.plasma-wayland-protocols
    kdePackages.extra-cmake-modules
    expat
    isocodes
    cairo
    enchant
    pango
    libthai
    libdatrie
    fribidi
    systemd
    gdk-pixbuf
    wayland
    wayland-protocols
    nlohmann_json
    libGL
    libuuid
    libselinux
    libsepol
    libxdmcp
    libxkbcommon
    libxcb-util
    libxcb-wm
    libxcb-keysyms
    xcb-imdkit
    xkeyboard_config
    libxkbfile
    librsvg
  ];

  cmakeFlags = lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    (lib.cmakeFeature "CMAKE_CROSSCOMPILING_EMULATOR" (stdenv.hostPlatform.emulator buildPackages))
  ];

  strictDeps = true;
  __structuredAttrs = true;
  doCheck = true;
  outputs = [
    "out"
    "dev"
  ];

  passthru = {
    updateScript = ./update.py;
    tests = {
      inherit (nixosTests) fcitx5;
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage.dev;
        versionCheck = true;
      };
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage.dev;
        versionCheck = true;
      };
    };
  };

  meta = {
    description = "Next generation of fcitx";
    homepage = "https://github.com/fcitx/fcitx5";
    changelog = "https://github.com/fcitx/fcitx5/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl21Plus;
    mainProgram = "fcitx5";
    maintainers = with lib.maintainers; [ poscat ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [
      "Fcitx5Config"
      "Fcitx5Core"
      "Fcitx5Module"
      "Fcitx5Utils"
    ];
    cmakeConfigModules = [
      "Fcitx5Config"
      "Fcitx5Core"
      "Fcitx5ModuleClipboard"
      "Fcitx5ModuleDBus"
      "Fcitx5ModuleEmoji"
      "Fcitx5ModuleNotificationItem"
      "Fcitx5ModuleNotifications"
      "Fcitx5ModuleQuickPhrase"
      "Fcitx5ModuleSpell"
      "Fcitx5ModuleTestFrontend"
      "Fcitx5ModuleTestIM"
      "Fcitx5ModuleUnicode"
      "Fcitx5ModuleWayland"
      "Fcitx5ModuleXCB"
      "Fcitx5Utils"
    ];
  };
})
