{ pkgs }:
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
    ccls
    bear
    gnumake
  ];

  # Add environment variables
  env = {
    CC = "${pkgs.clang}/bin/clang";
    CXX = "${pkgs.clang}/bin/clang++";
    KBUILD = "${pkgs.linuxPackages_latest.kernel.dev}/lib/modules/${pkgs.linuxPackages_latest.kernel.modDirVersion}/build";
  };

  # Load custom bash code
  shellHook = ''

  '';
}
