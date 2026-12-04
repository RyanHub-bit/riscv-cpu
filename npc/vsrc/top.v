module top(
    input wire clk,
    input wire rst,
    input wire [7:0] io_in, 
    output reg [7:0] io_out,
    // 引出内部信号供外部观察
    output wire [3:0] out_pc,
    output wire [7:0] out_inst
);

    // 程序计数器
    reg [3:0] pc;
    wire [3:0] next_pc;
    always @(posedge clk or posedge rst) begin
        if (rst) pc <= 4'd0;
        else     pc <= next_pc;
    end

    // 指令存储器
    reg [7:0] inst;
    always @(*) begin
        case(pc)
            4'd0: inst = 8'b10_01_00_01; // li r1, 1
            4'd1: inst = 8'b01_1_01_000; // io out, r1
            4'd2: inst = 8'b10_10_00_10; // li r2, 2
            4'd3: inst = 8'b00_01_01_10; // add r1, r1, r2
            4'd4: inst = 8'b01_1_01_000; // io out, r1
            4'd5: inst = 8'b11_1111_10;  
            default: inst = 8'h00;
        endcase
    end

    // 译码
    wire [1:0] opcode = inst[7:6];
    wire [1:0] rd     = inst[5:4];
    wire [1:0] rs1    = inst[3:2];
    wire [1:0] rs2    = inst[1:0];
    wire [1:0] s      = inst[3:2];
    wire [1:0] imm    = inst[1:0];
    wire       io_we  = inst[5]; 
    wire [3:0] offset = inst[5:2]; 
    wire [1:0] io_rd = inst[4:3]; 

    // 寄存器堆
    reg [7:0] regs [0:3];
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for(i=0; i<4; i=i+1) regs[i] <= 8'd0;
        end else begin
            if (opcode == 2'b00) begin 
                regs[rd] <= regs[rs1] + regs[rs2]; // add
            end 
            else if (opcode == 2'b10) begin 
                regs[rd] <= {6'd0, imm} << (s << 1); // li 移位
            end
            else if (opcode == 2'b01 && io_we == 1'b0) begin 
                regs[rd] <= io_in; // io 读
            end
        end
    end

    // IO 输出
    always @(posedge clk) begin
        if (opcode == 2'b01 && io_we == 1'b1) begin
            io_out <= regs[io_rd];
        end
    end

    // PC 计算
    wire [3:0] pc_plus_1 = pc + 4'd1;
    // 【修正】直接相加，Verilator 会自动截断，不再报警告
    wire [3:0] pc_plus_offset = pc + offset; 
    
    assign next_pc = (opcode == 2'b11 && regs[rs2] != 0) ? pc_plus_offset : pc_plus_1;

    // 端口连接
    assign out_pc = pc;
    assign out_inst = inst;

endmodule