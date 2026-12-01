import sys

# turns Spike's spike.cc into spike_entry.cc (main -> spike_entry, plus a hook for SystemC)
spike = sys.argv[1] if len(sys.argv) > 1 else "/home/ubuntu/riscv-isa-sim"
out = sys.argv[2] if len(sys.argv) > 2 else "spike_entry.cc"

s = open(spike + "/spike_main/spike.cc").read()

a = "int main(int argc, char** argv)"
b = "auto return_code = s.run();"
assert s.count(a) == 1 and s.count(b) == 1

s = s.replace(a, "int (*sc_run_hook)(sim_t&) = nullptr;\nint spike_entry(int argc, char** argv)")
s = s.replace(b, "auto return_code = sc_run_hook ? sc_run_hook(s) : s.run();")

open(out, "w").write(s)
print("wrote", out)
