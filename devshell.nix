{ pkgs, perSystem, ... }:
let
  udevHidBpfSrc = "${perSystem.self.udev-hid-bpf.dev}/share/udev-hid-bpf/source";
in
pkgs.mkShell {
  # Add build dependencies
  packages = with pkgs; [
    llvmPackages.clang-unwrapped
    llvm
    libbpf
    bpftools
    linuxHeaders
    #linuxPackages.kernel.dev
    linuxPackages_latest.kernel.dev
    pkg-config
    ccls
    bear
    gnumake
  ];

  # Add environment variables
  env = {
    CC = "${pkgs.clang}/bin/clang";
    CXX = "${pkgs.clang}/bin/clang++";
    KBUILD = "${pkgs.linuxPackages_latest.kernel.dev}/lib/modules/${pkgs.linuxPackages_latest.kernel.modDirVersion}/build";
    UDEV_HID_BPF_DIR = "${udevHidBpfSrc}";
  };

  # Load custom bash code
  shellHook = ''

  '';
}
