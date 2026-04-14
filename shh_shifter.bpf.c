#include "vmlinux.h"
#include "hid_bpf.h"
#include "hid_bpf_helpers.h"
#include <bpf/bpf_tracing.h>

#define RDESC_MAX 4096
#define SHH_SHIFTER_VENDOR_ID 0x16c0
#define SHH_SHIFTER_PRODUCT_ID 0x05e1

HID_BPF_CONFIG(
    HID_DEVICE(BUS_USB, HID_GROUP_GENERIC, SHH_SHIFTER_VENDOR_ID, SHH_SHIFTER_PRODUCT_ID)
);

static __always_inline bool match_pat(const __u8 *p)
{
    return p[0] == 0x05 &&
           p[1] == 0x01 &&
           p[2] == 0x09 &&
           p[3] == 0x05 &&
           p[4] == 0xA1 &&
           p[5] == 0x01;
}

SEC("struct_ops/hid_device_event")
int BPF_PROG(shh_shifter_descriptor, struct hid_bpf_ctx *hctx, enum hid_report_type type)
{
  __u8 *rdesc = hid_bpf_get_data(hctx, 0, RDESC_MAX);

  if (!rdesc)
    return 0;

  const __u8 pat[] = { 0x05, 0x01, 0x09, 0x05, 0xA1, 0x01 };

#ifdef HAVE_HID_BPF_CTX_SIZE
  int size = hctx->size;
  if (size > RDESC_MAX) size = RDESC_MAX;
#else
  int size = RDESC_MAX;
#endif

  for (int i = 0; i <= RDESC_MAX - 6; i++) {
    if (i > size - 6)
      break;
    if (match_pat(&rdesc[i])) {
      rdesc[i + 3] = 0x04;
      break;
    }
  }
  
  return 0;
}


SEC(".struct_ops.link")
struct hid_bpf_ops input_modifier = {
    .hid_device_event = (void *)shh_shifter_descriptor,
};

char _license[] SEC("license") = "GPL";
