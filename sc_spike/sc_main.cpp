#include <systemc>
#include "riscv/sim.h"
using namespace sc_core;

extern "C" uint64_t g_now_ns;               // defined in Spike's cachesim.cc
extern int (*sc_run_hook)(sim_t&);
int spike_entry(int argc, char** argv);

SC_MODULE(SpikeISS) {
  sim_t* sim;
  int rc = 0;
  uint64_t insns = 0;
  SC_HAS_PROCESS(SpikeISS);
  SpikeISS(sc_module_name n, sim_t* s) : sc_module(n), sim(s) { SC_THREAD(run); }

  void run() {
    sim->sc_begin();
    while (!sim->sc_finished()) {
      g_now_ns = sc_time_stamp().value() / 1000;   // ps -> ns
      sim->sc_step_one();                           // exactly one instruction
      if ((++insns & 0xFF) == 0) sim->sc_poll();    // service tohost/fromhost
      wait(1, SC_NS);                               // 1 GHz: one instruction per ns
    }
    rc = sim->sc_end();
    std::cerr << "[SC] done: " << insns << " instructions, "
              << sc_time_stamp() << std::endl;
    sc_stop();
  }
};

static int run_hook(sim_t& s) {
  SpikeISS iss("iss", &s);
  sc_start();
  return iss.rc;
}

int sc_main(int argc, char** argv) {
  sc_run_hook = run_hook;
  return spike_entry(argc, argv);
}
