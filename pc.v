`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:02:47
// Design Name: 
// Module Name: pc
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


module pc (
    input  wire        clk,
    input  wire        rst,
    input  wire        PCWrite, //PC写使能
    input  wire [31:0] nextPC,  //下一条取指的地址
    output reg  [31:0] PC       //pc寄存器本体
);

    always @(posedge clk) begin
        if (rst) begin
            PC <= 32'b0;
        end else if (PCWrite) begin
            PC <= nextPC;
        end
        //PCWrite=0时，不进入任何赋值分支实现 stall
    end

endmodule



