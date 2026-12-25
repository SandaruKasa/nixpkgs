{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  aws-c-common,
  nix,
  aws-lc,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "aws-c-cal";
  # nixpkgs-update: no auto update
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "awslabs";
    repo = "aws-c-cal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7oKJcvoMpHVsajVkBYkAypBn1IXsddylN9Sq9KDYLwM=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  doCheck = true;
  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [ cmake ];

  propagatedBuildInputs = [
    aws-c-common
    aws-lc
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" stdenv.hostPlatform.hasSharedLibraries)
  ];

  postPatch = ''
    # Force consumers to look up aws-lc in config mode, lookup would fail otherwise
    substituteInPlace cmake/aws-c-cal-config.cmake \
      --replace-fail 'find_dependency(crypto)' 'find_dependency(crypto CONFIG)'
  '';

  passthru.tests = {
    inherit nix;
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage.dev;
      versionCheck = false;
    };
  };

  meta = {
    description = "AWS Crypto Abstraction Layer";
    homepage = "https://github.com/awslabs/aws-c-cal";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      sandarukasa
    ];
    cmakeConfigModules = [ "aws-c-cal" ];
  };
})
