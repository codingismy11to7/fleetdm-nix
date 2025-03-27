{
  stdenv,
  requireFile,
  dpkg,
  makeWrapper,
}:
stdenv.mkDerivation rec {
  pname = "fleet";
  version = "1.38.1";

  src = requireFile {
    name = "fleet-osquery_${version}_amd64.deb";
    url = "https://gitlab.com/gitlab-com/gl-security/corp/tooling/fleet-builds/-/releases";
    hash = "sha256-Pkska0PKpliv9hk6KAzAFvxwqM/OcPBVp8RtzoeU41k=";
  };

  nativeBuildInputs = [
    dpkg
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r ./* $out

    makeWrapper "$out/opt/orbit/bin/orbit/linux/stable/orbit" "$out/bin/orbit"
    makeWrapper "$out/opt/orbit/bin/osqueryd/linux/stable/osqueryd" "$out/bin/osqueryd"

    runHook postInstall
  '';
}
