{ lib, pkgs, ... }:

let
  releases = {
    x86_64-linux = {
      platform = "linux-x64";
      sha256 = "46e3bfbc9d783da4c7013a49cd99528a3f02aa5496ba4e7bfce6397d3f2740e5";
    };
    aarch64-linux = {
      platform = "linux-arm64";
      sha256 = "8d5dd92fcebe4c68a49683710bd212fc156a791efdf2087cb07c901bc2385781";
    };
  };
  release = releases.${pkgs.stdenv.hostPlatform.system};

  github-copilot-cli = pkgs.stdenv.mkDerivation rec {
    pname = "github-copilot-cli";
    version = "1.0.125";

    src = pkgs.fetchurl {
      url = "https://github.com/github/copilot-cli/releases/download/v${version}/copilot-${release.platform}.tar.gz";
      inherit (release) sha256;
    };

    nativeBuildInputs = [ pkgs.autoPatchelfHook pkgs.makeWrapper ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib pkgs.zlib ];

    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    # Preserve the executable's embedded application data.
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 copilot "$out/bin/copilot"
      wrapProgram "$out/bin/copilot" \
        --set COPILOT_AUTO_UPDATE false
      runHook postInstall
    '';

    meta = {
      description = "GitHub Copilot CLI";
      homepage = "https://github.com/github/copilot-cli";
      license = lib.licenses.unfree;
      platforms = builtins.attrNames releases;
      mainProgram = "copilot";
    };
  };
in
{
  environment.systemPackages = [ github-copilot-cli ];
}
