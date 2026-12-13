#include <cstdint>
#include "limine.h"

namespace {

// Request Limine Boot Protocol base revision 6
__attribute__((used, section(".limine_requests")))
volatile std::uint64_t limine_base_revision[] = LIMINE_BASE_REVISION(6);

// Markers telling Limine where to scan for requests in the ELF binary
__attribute__((used, section(".limine_requests_start")))
volatile std::uint64_t limine_requests_start_marker[] = LIMINE_REQUESTS_START_MARKER;

__attribute__((used, section(".limine_requests_end")))
volatile std::uint64_t limine_requests_end_marker[] = LIMINE_REQUESTS_END_MARKER;

// Halt the CPU cleanly forever
[[noreturn]] void hcf() {
    for (;;) {
        asm volatile ("cli; hlt");
    }
}

} // namespace

extern "C" void kmain() {
    // Verify Limine understood our requested base revision
    if (!LIMINE_BASE_REVISION_SUPPORTED(limine_base_revision)) {
        hcf();
    }

    // Running in 64-bit Long Mode inside your C++ kernel
    hcf();
}