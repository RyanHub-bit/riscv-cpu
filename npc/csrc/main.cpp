#include <stdio.h>
#include "Vtop.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vtop* top = new Vtop;

    top->clk = 0; 
    top->rst = 1;
    top->io_in = 0;

    for (int time = 0; time < 12; time++) {
        // 模拟时钟
        top->clk = 0; top->eval();
        top->clk = 1; top->eval();

        if (time == 1) top->rst = 0; // 释放复位

        // 打印端口数据
        printf("时间周期 %02d | PC = %d | 指令 = %02x | IO输出(LED) = %d\n", 
               time, 
               top->out_pc, 
               top->out_inst, 
               top->io_out);
    }

    top->final();
    delete top;
    return 0;
}