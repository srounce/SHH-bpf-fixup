{ pkgs, perSystem, ... }:
let
  udevHidBpfSrc = "${perSystem.self.udev-hid-bpf.dev}/share/udev-hid-bpf/source";
in
pkgs.mkShell {
  packages = with pkgs; [
    llvmPackages.clang-unwrapped
    llvm
    libbpf
    bpftools
    linuxHeaders
    linuxPackages_latest.kernel.dev
    pkg-config
    gettext
    ccls
    bear
    gnumake
  ];

  env = {
    CC = "${pkgs.clang}/bin/clang";
    CXX = "${pkgs.clang}/bin/clang++";
    KBUILD = "${pkgs.linuxPackages_latest.kernel.dev}/lib/modules/${pkgs.linuxPackages_latest.kernel.modDirVersion}/build";
    UDEV_HID_BPF_DIR = udevHidBpfSrc;
  };

  shellHook = "";
}
