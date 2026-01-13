`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:04:06
// Design Name: 
// Module Name: imem
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module imem (
    input  wire [31:0] addr,   //指令地址
    output wire [31:0] instr   //对应指令
);
    localparam integer DEPTH = 1024;
    reg [31:0] mem[0:DEPTH-1];//存放指令的数组（寄存器数组）
    
    assign instr = mem[addr[31:2]];//按word寻址
    
    integer k;
    reg [1023:0] memfile;

    initial begin
        //清零mem
        for (k=0; k<DEPTH; k=k+1)
            mem[k] = 32'h0000_0000;
        memfile = "prog.hex";
        if ($value$plusargs("IMEM=%s", memfile)) begin
            $display("[IMEM] load file from plusargs: %0s", memfile);
        end else begin
            $display("[IMEM] load default file: %0s", memfile);
        end
        $readmemh(memfile, mem);
    end

endmodule




