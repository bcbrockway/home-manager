{ lib
, stdenvNoCC
, fetchurl
, dpkg
}:

# Ubuntu Font Family 0.869, variable Ubuntu and Ubuntu Mono only. The files are taken from the
# same fonts-ubuntu .deb that Ubuntu 24.04 ships, and UbuntuMono[wght].ttf is byte-identical to
# /usr/share/fonts/truetype/ubuntu/UbuntuMono[wght].ttf on the work laptop, so the look matches
# whether the font comes from Nix or from apt.
#
# Do not use pkgs.ubuntu-classic here: that is version 0.83 (static, shorter line height), and
# two different "Ubuntu Mono" faces make kitty's font choice flip between generations.
stdenvNoCC.mkDerivation {
  pname = "ubuntu-font-family";
  version = "0.869";

  src = fetchurl {
    url = "https://archive.ubuntu.com/ubuntu/pool/main/f/fonts-ubuntu/fonts-ubuntu_0.869+git20240321-0ubuntu1_all.deb";
    hash = "sha256-UsCaIxI5ApwLUxZ9ff/QydanFNXq+D51j8FclxjjtlM=";
  };

  nativeBuildInputs = [ dpkg ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    dpkg-deb -x $src extracted
    install -m444 -Dt $out/share/fonts/truetype/ubuntu \
      'extracted/usr/share/fonts/truetype/ubuntu/Ubuntu[wdth,wght].ttf' \
      'extracted/usr/share/fonts/truetype/ubuntu/Ubuntu-Italic[wdth,wght].ttf' \
      'extracted/usr/share/fonts/truetype/ubuntu/UbuntuMono[wght].ttf' \
      'extracted/usr/share/fonts/truetype/ubuntu/UbuntuMono-Italic[wght].ttf'

    runHook postInstall
  '';

  meta = {
    description = "Ubuntu and Ubuntu Mono variable fonts (0.869, as shipped in Ubuntu 24.04 fonts-ubuntu)";
    homepage = "https://design.ubuntu.com/font";
    license = lib.licenses.ufl;
    platforms = lib.platforms.all;
  };
}
