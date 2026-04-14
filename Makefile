BPF_CLANG ?= clang
PKG_CONFIG ?= pkg-config
ENVSUBST ?= envsubst
BPF_TARGET_ARCH ?= x86
PREFIX ?= /usr/local
DESTDIR ?=
UDEV_RULES_DIR ?= $(DESTDIR)$(PREFIX)/lib/udev/rules.d
UDEV_HWDB_DIR ?= $(DESTDIR)$(PREFIX)/lib/udev/hwdb.d

# Base flags for eBPF
BPF_CFLAGS_BASE := -O2 -g -target bpf -D__TARGET_ARCH_$(BPF_TARGET_ARCH)

BPF_CFLAGS_NIX := $(filter-out \
  -fstack-protector% \
  -fzero-call-used-regs=% \
  -fcf-protection% \
  -mshstk \
  -mbranch-protection=% \
  -Werror=format-security \
  -D_FORTIFY_SOURCE=% \
  ,$(NIX_CFLAGS_COMPILE))

BPF_PKGCFG := $(shell $(PKG_CONFIG) --cflags libbpf 2>/dev/null)

UDEV_HID_BPF_DIR ?=
UDEV_HID_BPF_BPF_DIR ?=
UDEV_HID_BPF_COMMON_DIRS := \
	/usr/share/udev-hid-bpf \
	/usr/src/udev-hid-bpf \
	/usr/local/share/udev-hid-bpf \
	/usr/local/src/udev-hid-bpf \
	vendor/udev-hid-bpf

ifeq ($(strip $(UDEV_HID_BPF_BPF_DIR)),)
ifneq ($(strip $(UDEV_HID_BPF_DIR)),)
UDEV_HID_BPF_BPF_DIR := $(UDEV_HID_BPF_DIR)/src/bpf
else
UDEV_HID_BPF_BPF_DIR := $(firstword $(foreach dir,$(UDEV_HID_BPF_COMMON_DIRS),$(if $(wildcard $(dir)/src/bpf/vmlinux.h),$(dir)/src/bpf)))
endif
endif

ifeq ($(strip $(UDEV_HID_BPF_BPF_DIR)),)
$(error Could not find udev-hid-bpf headers. Set UDEV_HID_BPF_DIR=/path/to/udev-hid-bpf or UDEV_HID_BPF_BPF_DIR=/path/to/src/bpf)
endif

BPF_VENDOR := -I$(UDEV_HID_BPF_BPF_DIR)
INSTALL_FIRMWARE_DIR := $(DESTDIR)$(PREFIX)/lib/firmware/hid/bpf
UDEV_HID_BPF_BIN ?= udev-hid-bpf
BPF_OBJECT_FILENAME := shh_shifter.bpf.o
BPF_OBJECT_REFERENCE ?= $(PREFIX)/lib/firmware/hid/bpf/$(BPF_OBJECT_FILENAME)
HID_BPF_HWDB_PREFIX ?= HID_BPF_SHH_SHIFTER_
HID_BPF_BUS ?= 0x0003
HID_BPF_GROUP ?= 0x0001
HID_BPF_VID ?= 0x16c0
HID_BPF_PID ?= 0x05e1
HID_BPF_BUS_HEX := $(shell printf "%04X" $$(($(HID_BPF_BUS))))
HID_BPF_GROUP_HEX := $(shell printf "%04X" $$(($(HID_BPF_GROUP))))
HID_BPF_VID_HEX := $(shell printf "%04X" $$(($(HID_BPF_VID))))
HID_BPF_PID_HEX := $(shell printf "%04X" $$(($(HID_BPF_PID))))

all: shh_shifter.bpf.o

check-env:
	@printf 'BPF_CLANG=%s\n' "$(BPF_CLANG)"
	@printf 'PKG_CONFIG=%s\n' "$(PKG_CONFIG)"
	@printf 'BPF_TARGET_ARCH=%s\n' "$(BPF_TARGET_ARCH)"
	@printf 'UDEV_HID_BPF_BPF_DIR=%s\n' "$(UDEV_HID_BPF_BPF_DIR)"
	@printf 'ENVSUBST=%s\n' "$(ENVSUBST)"
	@printf 'BPF_OBJECT_REFERENCE=%s\n' "$(BPF_OBJECT_REFERENCE)"
	@command -v "$(BPF_CLANG)" >/dev/null || { echo "$(BPF_CLANG) not found" >&2; exit 1; }
	@command -v "$(PKG_CONFIG)" >/dev/null || { echo "$(PKG_CONFIG) not found" >&2; exit 1; }
	@command -v "$(ENVSUBST)" >/dev/null || { echo "$(ENVSUBST) not found" >&2; exit 1; }
	@test -f "$(UDEV_HID_BPF_BPF_DIR)/vmlinux.h" || { echo "vmlinux.h not found under $(UDEV_HID_BPF_BPF_DIR)" >&2; exit 1; }
	@test -f "$(UDEV_HID_BPF_BPF_DIR)/hid_bpf.h" || { echo "hid_bpf.h not found under $(UDEV_HID_BPF_BPF_DIR)" >&2; exit 1; }

shh_shifter.bpf.o: shh_shifter.bpf.c
	$(BPF_CLANG) $(BPF_CFLAGS_BASE) $(BPF_PKGCFG) $(BPF_CFLAGS_NIX) $(BPF_VENDOR) -c $< -o $@

81-hid-bpf.rules: 81-hid-bpf.rules.in
	UDEV_HID_BPF_BIN='$(UDEV_HID_BPF_BIN)' \
	BPF_OBJECT_REFERENCE='$(BPF_OBJECT_REFERENCE)' \
	$(ENVSUBST) '$$UDEV_HID_BPF_BIN $$BPF_OBJECT_REFERENCE' < $< > $@

81-shh-shifter.hwdb: 81-shh-shifter.hwdb.in
	@test -n "$(HID_BPF_BUS)" || { echo "HID_BPF_BUS is required" >&2; exit 1; }
	@test -n "$(HID_BPF_GROUP)" || { echo "HID_BPF_GROUP is required" >&2; exit 1; }
	@test -n "$(HID_BPF_VID)" || { echo "HID_BPF_VID is required" >&2; exit 1; }
	@test -n "$(HID_BPF_PID)" || { echo "HID_BPF_PID is required" >&2; exit 1; }
	HID_BPF_BUS_HEX='$(HID_BPF_BUS_HEX)' \
	HID_BPF_GROUP_HEX='$(HID_BPF_GROUP_HEX)' \
	HID_BPF_VID_HEX='$(HID_BPF_VID_HEX)' \
	HID_BPF_PID_HEX='$(HID_BPF_PID_HEX)' \
	HID_BPF_HWDB_PREFIX='$(HID_BPF_HWDB_PREFIX)' \
	BPF_OBJECT_FILENAME='$(BPF_OBJECT_FILENAME)' \
	$(ENVSUBST) '$$HID_BPF_BUS_HEX $$HID_BPF_GROUP_HEX $$HID_BPF_VID_HEX $$HID_BPF_PID_HEX $$HID_BPF_HWDB_PREFIX $$BPF_OBJECT_FILENAME' < $< > $@

udev-files: 81-hid-bpf.rules 81-shh-shifter.hwdb

install: shh_shifter.bpf.o udev-files
	install -d "$(INSTALL_FIRMWARE_DIR)"
	install -d "$(UDEV_RULES_DIR)"
	install -d "$(UDEV_HWDB_DIR)"
	install -m644 shh_shifter.bpf.o "$(INSTALL_FIRMWARE_DIR)/$(BPF_OBJECT_FILENAME)"
	install -m644 81-hid-bpf.rules "$(UDEV_RULES_DIR)/81-hid-bpf.rules"
	install -m644 81-shh-shifter.hwdb "$(UDEV_HWDB_DIR)/81-shh-shifter.hwdb"

clean:
	rm -f shh_shifter.bpf.o 81-hid-bpf.rules 81-shh-shifter.hwdb

.PHONY: all check-env udev-files install clean
