#!/bin/bash
# usage: ./run_point.sh RATIO PAUSE
# builds the workload, runs it in Spike inside SystemC at 1 GHz, saves the miss log and plots the histograms
set -e
R=${1:-50}
P=${2:-0}
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p $HERE/results

cd $HERE/workload
./build.sh $R $P

MISS_LOG=$HERE/results/miss_r${R}_p${P}.txt $HERE/sc_spike/spike_sc --ic=64:4:64 --dc=64:4:64 --l2=1024:8:64 out/mess_r${R}_p${P} 2>&1 | grep "\[SC\]"

python3 plot_final.py $HERE/results/miss_r${R}_p${P}.txt "ratio $R, pause $P" $HERE/results/hist_r${R}_p${P}
