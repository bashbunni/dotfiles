{ lib, pkgs, ... }:

let
  version = "1.0.125";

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

  release =
    releases.${pkgs.stdenv.hostPlatform.system}
      or (throw "Unsupported system for github-copilot-cli: ${pkgs.stdenv.hostPlatform.system}");

  copilot-unwrapped = pkgs.stdenv.mkDerivation {
    pname = "github-copilot-cli-unwrapped";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/github/copilot-cli/releases/download/v${version}/copilot-${release.platform}.tar.gz";
      inherit (release) sha256;
    };

    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    dontPatchELF = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 copilot "$out/bin/copilot"
      runHook postInstall
    '';

    meta = {
      description = "GitHub Copilot CLI (unwrapped binary)";
      homepage = "https://github.com/github/copilot-cli";
      license = lib.licenses.unfree;
      platforms = builtins.attrNames releases;
      mainProgram = "copilot";
    };
  };

  github-copilot-cli = pkgs.buildFHSEnv {
    name = "copilot";
    targetPkgs = p: with p; [
      copilot-unwrapped
      stdenv.cc.cc.lib
      zlib
      openssl
      cacert
    ];
    profile = ''
      export COPILOT_AUTO_UPDATE=false
      export SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt
      export NIX_SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt
    '';
    runScript = "copilot";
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
