#!/bin/bash
# usage: ./build.sh RATIO PAUSE   ->   out/mess_r<RATIO>_p<PAUSE>
set -e
R=${1:-50}
P=${2:-0}
mkdir -p out
riscv64-unknown-elf-gcc -O2 -march=rv64imac -mabi=lp64 -mcmodel=medany \
  -static -nostdlib -nostartfiles -ffreestanding \
  -DRATIO=$R -DPAUSE=$P \
  -T link.ld crt.S mess_main.c mess_kernel_gen.c mess_nop.c -lgcc \
  -o out/mess_r${R}_p${P}
echo "built out/mess_r${R}_p${P}"
