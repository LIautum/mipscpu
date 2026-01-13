`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 23:04:13
// Design Name: 
// Module Name: mem_wb_reg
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


module mem_wb_reg (
    input wire clk,
    input wire rst,
    
    input  wire [31:0] pc_in,
    output reg  [31:0] pc_out,
    
    input wire [31:0] mem_out_in, //dmem读出数据
    input wire [31:0] alu_out_in, //ALU结果
    input wire [4:0]  rd_in,      //目的寄存器号
    //控制信号
    input wire RegWrite_in, //=1 WB阶段需要写寄存器
    input wire MemToReg_in, //=1 WB写回数据来自mem_out =0WB写回数据来自alu_out

    output reg  [31:0] mem_out_out,
    output reg  [31:0] alu_out_out,
    output reg  [4:0]  rd_out,
    //控制信号
    output reg RegWrite_out,
    output reg MemToReg_out
);
    always @(posedge clk) begin
        //复位
        if (rst) begin
            mem_out_out  <= 0;
            alu_out_out  <= 0;
            rd_out       <= 0;
            RegWrite_out <= 0;
            MemToReg_out <= 0;
        end else begin
            mem_out_out  <= mem_out_in;
            alu_out_out  <= alu_out_in;
            rd_out       <= rd_in;
            RegWrite_out <= RegWrite_in;
            MemToReg_out <= MemToReg_in;
            
            pc_out       <= pc_in; 
        end
    end
endmodule


