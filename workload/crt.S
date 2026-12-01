    .section .text.init
    .globl _start
_start:
    la sp, _stack_top
    call main
    slli a0, a0, 1
    ori  a0, a0, 1
    la   t0, tohost
    sd   a0, 0(t0)
1:  j 1b
