{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  neon,
  libdiscid,
  libxml2,
  pkg-config,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmusicbrainz";
  version = "5.1.0-unstable-2025-07-12";

  __structuredAttrs = true;
  strictDeps = true;
  enableParallelBuilding = true;
  doCheck = false; # no tests

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "metabrainz";
    repo = "libmusicbrainz";
    rev = "4efbed3afae11ef68281816088d7cf3d0f704dfe";
    hash = "sha256-2nMm+vm/uOT7AzTQIvfpmBsNYApZF0mekDEgt7tC6fw=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    neon
    libdiscid
    libxml2
  ];

  passthru = {
    tests = {
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage.dev;
        versionCheck = true;
        version = "5.1.0";
      };
    };
  };

  meta = {
    homepage = "http://musicbrainz.org/doc/libmusicbrainz";
    description = "MusicBrainz Client Library";
    longDescription = ''
      The libmusicbrainz (also known as mb_client or MusicBrainz Client
      Library) is a development library geared towards developers who wish to
      add MusicBrainz lookup capabilities to their applications.
    '';
    platforms = lib.platforms.all;
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [
      sandarukasa
    ];
    pkgConfigModules = [
      "libmusicbrainz5"
      "libmusicbrainz5cc"
    ];
  };
})
