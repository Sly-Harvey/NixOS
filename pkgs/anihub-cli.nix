{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  mpv,
  cacert,
}:

stdenv.mkDerivation {
  pname = "anihub-cli";
  version = "0.10.0";

  src = fetchurl {
    url = "https://github.com/NEO-LAX/anihub-cli/releases/download/v0.10.0/anihub-cli-x86_64-unknown-linux-gnu";
    hash = "sha256-AId+3BaD1a5BiH/gmnu+TbVU+f3WU+Z0HeCSeAJVzBs=";
  };

  dontUnpack = true;
  dontBuild = true;
  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/anihub-cli"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/anihub-cli" \
      --prefix PATH : ${lib.makeBinPath [ mpv ]} \
      --set SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt" \
      --set NIX_SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt"
  '';

  meta = {
    description = "Unofficial terminal client for AniHub with Ukrainian dubbing";
    homepage = "https://github.com/NEO-LAX/anihub-cli";
    license = lib.licenses.mit;
    mainProgram = "anihub-cli";
    platforms = [ "x86_64-linux" ];
  };
}
