{ pkgs, ... }:
let
  src = pkgs.fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "libevdev";
    repo = "udev-hid-bpf";
    rev = "5a09e85b5a7a6130f1e894aa096fefb8dec66ee8";
    hash = "sha256-KisBYnFMXfVdcQw41amsoTomqZnxW4+N1EqBmdUmgrw=";
  };

  cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
    inherit src;
    hash = "sha256-cf5FLPT581Dy4msM1hdvflN1OHij+sVdZwLHyRRYWw8=";
  };
in
pkgs.stdenv.mkDerivation {
  pname = "udev-hid-bpf";
  version = "2.2.0-20251121";

  inherit src cargoDeps;
  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = with pkgs; [
    meson
    ninja
    pkg-config
    llvmPackages.clang-unwrapped
    bpftools
    cargo
    rustc
    rustPlatform.cargoSetupHook
    python3
  ];

  buildInputs = with pkgs; [
    libbpf
    elfutils
    zlib
    systemd
    linuxHeaders
  ];

  mesonFlags = [
    "-Dtests=disabled"
    "-Dbpf-compiler=clang"
    "-Dvmlinux-h=provided"
    "-Dvmlinux-h-path=${src}/src/bpf/vmlinux.h"
    "-Dudevdir=${placeholder "out"}/lib/udev"
  ];

  CC = "${pkgs.llvmPackages.clang-unwrapped}/bin/clang";
  C_INCLUDE_PATH = "${pkgs.linuxHeaders}/include";
  CPATH = "${pkgs.linuxHeaders}/include";

  postPatch = ''
    patchShebangs tools/generate-hwdb.py
  '';

  postInstall = ''
    install -d "$dev/share/udev-hid-bpf"
    cp -r --no-preserve=mode,ownership "${src}" "$dev/share/udev-hid-bpf/source"
    chmod -R u+w "$dev/share/udev-hid-bpf/source"
  '';
}
