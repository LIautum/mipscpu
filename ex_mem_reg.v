`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 23:03:14
// Design Name: 
// Module Name: ex_mem_reg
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


module ex_mem_reg (
    input wire clk,
    input wire rst,

    input wire [31:0] alu_out_in,   //EX阶段ALU结果
    input wire [31:0] store_data_in,//准备写入内存的数据：
    input wire [4:0]  rd_in,         //目的寄存器号
    //控制信号
    input wire MemRead_in, // =1 下一阶段MEM要读数据存储器
    input wire MemWrite_in,// =1 下一阶段MEM要写数据存储器
    input wire RegWrite_in,// =1 最终WB要写寄存器
    input wire MemToReg_in,// =1 WB写回数据来自内存 =0WB写回数据来自ALU
    
    input  wire [31:0] pc_in,
    output reg  [31:0] pc_out,

    output reg [31:0] alu_out_out,
    output reg [31:0] store_data_out,
    output reg [4:0]  rd_out,
    //控制信号
    output reg MemRead_out, //MEM阶段读内存使能
    output reg MemWrite_out,//MEM阶段写内存使能
    output reg RegWrite_out,//是否写寄存器
    output reg MemToReg_out //写回选择
    
    
);
    always @(posedge clk) begin
        //复位
        if (rst) begin
            alu_out_out    <= 0;
            store_data_out <= 0;
            rd_out         <= 0;
            MemRead_out    <= 0;
            MemWrite_out   <= 0;
            RegWrite_out   <= 0;
            MemToReg_out   <= 0;
        end else begin
            alu_out_out    <= alu_out_in;
            store_data_out <= store_data_in;
            rd_out         <= rd_in;
            MemRead_out    <= MemRead_in;
            MemWrite_out   <= MemWrite_in;
            RegWrite_out   <= RegWrite_in;
            MemToReg_out   <= MemToReg_in;
            
            pc_out         <= pc_in; 
        end
    end
endmodule





