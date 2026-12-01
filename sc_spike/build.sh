#!/bin/bash
set -e
SPIKE=${SPIKE:-/home/ubuntu/riscv-isa-sim}
SC=${SYSTEMC_HOME:-/opt/systemc}
B=$SPIKE/build

# same include flags Spike's own Makefile uses
DEFS='-DPREFIX="/home/ubuntu/spike-sc"'
INC="-I$B -I$SPIKE -I$SPIKE/fdt -iquote $B -iquote $SPIKE/fesvr -iquote $SPIKE/riscv -iquote $SPIKE/disasm -iquote $SPIKE/customext -iquote $SPIKE/fdt -iquote $SPIKE/softfloat -iquote $SPIKE/spike_main"

python3 make_spike_entry.py $SPIKE spike_entry.cc
g++ -std=c++2a -O2 -fPIC $DEFS $INC -c spike_entry.cc -o spike_entry.o
g++ -std=c++2a -O2 -fPIC $DEFS $INC -I$SC/include -DSC_CPLUSPLUS=201703L -c sc_main.cpp -o sc_main.o
g++ spike_entry.o sc_main.o $B/extension.o -Wl,--start-group $B/libriscv.a $B/libdisasm.a $B/libsoftfloat.a $B/libfesvr.a $B/libfdt.a -Wl,--end-group -L$SC/lib -lsystemc -Wl,-rpath,$SC/lib -lboost_regex -lpthread -ldl -o spike_sc
echo "built spike_sc"
