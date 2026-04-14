BPF_CLANG ?= clang

# Base flags for eBPF
BPF_CFLAGS_BASE := -O2 -g -target bpf -D__TARGET_ARCH_x86

BPF_CFLAGS_NIX := $(filter-out \
  -fstack-protector% \
  -fzero-call-used-regs=% \
  -fcf-protection% \
  -mshstk \
  -mbranch-protection=% \
  -Werror=format-security \
  -D_FORTIFY_SOURCE=% \
  ,$(NIX_CFLAGS_COMPILE))

BPF_PKGCFG := $(shell pkg-config --cflags libbpf 2>/dev/null)

BPF_VENDOR := -Ivendor/udev-hid-bpf/src/bpf

all: shh_shifter.bpf.o

shh_shifter.bpf.o: shh_shifter.bpf.c
	$(BPF_CLANG) $(BPF_CFLAGS_BASE) $(BPF_PKGCFG) $(BPF_CFLAGS_NIX) $(BPF_VENDOR) -c $< -o $@

clean:
	rm -f shh_shifter.bpf.o
