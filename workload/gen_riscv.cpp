#include <iostream>
#include "SystemDetection.h"
#include "KernelTypes.h"
#include "Codegen.h"

int main() {
    CPUCapabilities caps{};
    caps.arch = CPUArchitecture::RISCV64;
    caps.cache_line_size_bytes = 64;
    caps.rvv_vector_bits = 0;               // scalar only: no vector instructions

    KernelConfig config;
    config.isa_mode = ISAMode::SCALAR;
    config.ratio_granularity = 10;          // generate ratios 0,10,...,100

    try {
        KernelGenerator gen(config, caps);
        gen.generate_kernel("/home/ubuntu/work/mess_gen");
        std::cout << "generated\n";
    } catch (const std::exception& e) {
        std::cerr << "ERROR: " << e.what() << "\n";
        return 1;
    }
}
