{ pkgs, ... }:
pkgs.stdenv.mkDerivation {
  pname = "hid-bpf-SHH-shifter";
  version = "0.0.1";

  src = ./..;

  nativeBuildInputs = with pkgs; [
    llvmPackages.clang-unwrapped
    libbpf
    gnumake
    pkg-config
  ];

  buildInputs = with pkgs; [
    linuxHeaders
  ];

  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 shh_shifter.bpf.o "$out/lib/firmware/hid/bpf/shh_shifter.bpf.o"
    runHook postInstall
  '';
}
