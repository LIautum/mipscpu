`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:04:39
// Design Name: 
// Module Name: dmem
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

module dmem #(
    parameter DEPTH = 1024
)(
    input wire clk,
    input wire MemRead, //读使能
    input wire MemWrite,//写使能
    input wire [31:0] addr, //访问地址
    input wire [31:0] wdata,//写入数据
    output wire [31:0] rdata//读出数据
);
    reg [31:0] mem[0:DEPTH-1];
    integer i;
    assign rdata = (MemRead) ? mem[addr[31:2]] : 32'b0;
    always @(posedge clk) begin
        if (MemWrite) begin
            mem[addr[31:2]] <= wdata;
        end
    end
    initial begin
        for (i=0; i<DEPTH; i=i+1)
            mem[i] = 32'b0;
    end
endmodule




