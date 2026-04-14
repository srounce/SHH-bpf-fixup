{ pkgs, perSystem, ... }:
let
  udevHidBpfSrc = "${perSystem.self.udev-hid-bpf.dev}/share/udev-hid-bpf/source";
  udevHidBpfBin = "${perSystem.self.udev-hid-bpf}/bin/udev-hid-bpf";
in
pkgs.stdenv.mkDerivation {
  pname = "hid-bpf-SHH-shifter";
  version = "0.0.1";

  src = ./../..;

  nativeBuildInputs = with pkgs; [
    llvmPackages.clang-unwrapped
    libbpf
    gnumake
    pkg-config
    gettext
  ];

  buildInputs = with pkgs; [
    linuxHeaders
  ];

  dontFixup = true;

  makeFlags = [ "UDEV_HID_BPF_DIR=${udevHidBpfSrc}" ];

  installPhase = ''
    runHook preInstall
    make install \
      UDEV_HID_BPF_DIR=${udevHidBpfSrc} \
      UDEV_HID_BPF_BIN=${udevHidBpfBin} \
      BPF_OBJECT_REFERENCE=$out/lib/firmware/hid/bpf/shh_shifter.bpf.o \
      DESTDIR=$out \
      PREFIX=
    runHook postInstall
  '';
}
