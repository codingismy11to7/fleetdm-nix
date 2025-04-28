{
  stdenv,
  lib,
  requireFile,
  dpkg,
  makeWrapper,
}:
let
  inherit (stdenv.hostPlatform) system;
  throwSystem = throw "Unsupported system for fleet: ${system}";

  version = "1.41.0";

  platform = {
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  }.${system} or throwSystem;

  hash = {
    # get hash with  nix hash convert --hash-algo sha256 "$( sha256sum ~/downloads/fleet-osquery_1.41.0_arm64.deb | awk '{ print $1 }' )";
    x86_64-linux = "sha256-zWZ4b7JRLk8jPPJRsQt0hq9OqiPe1cdC6ctp5Zd6ryo=";
    aarch64-linux = "sha256-e+xDmkb0nG8AodQPTDhn/ao+L5NMbJApGTCOm3lrfnk=";
  }.${system} or throwSystem;
in
stdenv.mkDerivation rec {
  pname = "fleet";
  inherit version;

  nativeBuildInputs = [
    dpkg
    makeWrapper
  ];

  src = requireFile {
    message = "Could not find fleet-osquery_${version}_${platform}.deb in the store. Please see the flake README.";
    name = "fleet-osquery_${version}_${platform}.deb";
    url = "https://gitlab.com/gitlab-com/gl-security/corp/tooling/fleet-builds/-/releases";
    inherit hash;
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r ./* $out

    makeWrapper "$out/opt/orbit/bin/orbit/linux-${platform}/stable/orbit" "$out/bin/orbit"
    makeWrapper "$out/opt/orbit/bin/osqueryd/linux-${platform}/stable/osqueryd" "$out/bin/osqueryd"

    runHook postInstall
  '';
}
