`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 23:02:21
// Design Name: 
// Module Name: if_id_reg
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

module if_id_reg (
    input wire clk,
    input wire rst,
    input wire write_en,//写使能 =0：stall
    input wire flush,   // 冲刷 =1：把输出清零，插入 NOP，丢弃错误路径指令
    input wire [31:0] instr_in,//IF阶段取到的指令
    input wire [31:0] pc4_in,  //IF阶段计算的PC+4

    input wire [31:0] pc_in,          //当前指令的PC
    input wire        pred_valid_in,  //BTB是否命中
    input wire        pred_taken_in,  //是否预测跳转
    input wire [31:0] pred_target_in, //预测目标地址
    
    output reg  [31:0] instr_out,
    output reg  [31:0] pc4_out,
    output reg  [31:0] pc_out,
    output reg         pred_valid_out,
    output reg         pred_taken_out,
    output reg  [31:0] pred_target_out
);

    always @(posedge clk) begin
        if (rst) begin
            //清空
            instr_out       <= 32'h0000_0000;
            pc4_out         <= 32'h0000_0000;
            pc_out          <= 32'h0000_0000;
            pred_valid_out  <= 1'b0;
            pred_taken_out  <= 1'b0;
            pred_target_out <= 32'h0000_0000;

        //flush
        end else if (flush) begin
            //把输出置0
            instr_out       <= 32'h0000_0000;
            pc4_out         <= 32'h0000_0000;

            pc_out          <= 32'h0000_0000;
            pred_valid_out  <= 1'b0;
            pred_taken_out  <= 1'b0;
            pred_target_out <= 32'h0000_0000;

        end else if (write_en) begin
            instr_out       <= instr_in;
            pc4_out         <= pc4_in;

            pc_out          <= pc_in;
            pred_valid_out  <= pred_valid_in;
            pred_taken_out  <= pred_taken_in;
            pred_target_out <= pred_target_in;
        end
    end

endmodule
