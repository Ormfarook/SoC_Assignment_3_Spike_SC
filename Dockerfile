FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential git cmake wget ca-certificates python3 python3-numpy python3-matplotlib \
    device-tree-compiler libboost-regex-dev libboost-system-dev gcc-riscv64-unknown-elf \
    && rm -rf /var/lib/apt/lists/*

# SystemC 3.0.2 (built with C++17)
RUN wget -q https://github.com/accellera-official/systemc/archive/refs/tags/3.0.2.tar.gz -O /tmp/systemc.tar.gz \
    && tar xf /tmp/systemc.tar.gz -C /tmp \
    && cd /tmp/systemc-3.0.2 && mkdir build && cd build \
    && cmake .. -DCMAKE_CXX_STANDARD=17 -DCMAKE_INSTALL_PREFIX=/opt/systemc -DCMAKE_INSTALL_LIBDIR=lib \
    && make -j$(nproc) && make install \
    && rm -rf /tmp/systemc*
ENV SYSTEMC_HOME=/opt/systemc
ENV LD_LIBRARY_PATH=/opt/systemc/lib

# Spike at the commit we used, with our changes applied
COPY spike_changes /home/ubuntu/spike_changes
RUN cd /home/ubuntu && git clone https://github.com/riscv-software-src/riscv-isa-sim.git \
    && cd riscv-isa-sim && git checkout $(tr -d "\r" < /home/ubuntu/spike_changes/spike_commit.txt) \
    && git submodule update --init --recursive \
    && git apply /home/ubuntu/spike_changes/spike_changes.patch \
    && mkdir build && cd build && ../configure --prefix=/home/ubuntu/spike-sc && make -j$(nproc)

# our SystemC wrapper, workload and scripts
COPY sc_spike /home/ubuntu/submission/sc_spike
COPY workload /home/ubuntu/submission/workload
COPY run_point.sh /home/ubuntu/submission/run_point.sh
RUN cd /home/ubuntu/submission/sc_spike && ./build.sh

WORKDIR /home/ubuntu/submission
