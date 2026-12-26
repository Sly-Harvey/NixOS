{
  lib,
  python3Packages,
  fetchPypi,
  makeWrapper,
  mpv,
  mpv-unwrapped,
  yt-dlp,
  ffmpeg,
}:

python3Packages.buildPythonApplication {
  pname = "ytcli-tui";
  version = "1.0.0";
  format = "pyproject";

  src = fetchPypi {
    # PyPI normalizes this distribution's archive name with underscores.
    pname = "ytcli_tui";
    version = "1.0.0";
    hash = "sha256-j73O/8diqcPmoCIYYfFHF1Un9UHsp0ixawaYfwGHuSE=";
  };

  nativeBuildInputs = [
    makeWrapper
    python3Packages.setuptools
    python3Packages.wheel
  ];

  dependencies = with python3Packages; [
    textual
    yt-dlp
    mpv
    pillow
  ];

  postFixup = ''
    wrapProgram "$out/bin/ytcli" \
      --prefix PATH : ${lib.makeBinPath [ mpv yt-dlp ffmpeg ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ mpv-unwrapped ]}
  '';

  meta = {
    description = "Keyboard-driven YouTube and YouTube Music TUI player";
    homepage = "https://github.com/CloudSnapManage/ytcli";
    license = lib.licenses.mit;
    mainProgram = "ytcli";
    platforms = lib.platforms.linux;
  };
}
