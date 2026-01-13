`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 23:02:45
// Design Name: 
// Module Name: id_ex_reg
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

module id_ex_reg (
    input wire clk,
    input wire rst,
    input wire flush,//冲刷

    input wire [31:0] pc4_in,  //ID的 pc+4
    input wire [31:0] rd1_in,
    input wire [31:0] rd2_in,
    input wire [31:0] imm_in,
    input wire [4:0]  rs_in,
    input wire [4:0]  rt_in,
    input wire [4:0]  rd_in,
    input wire [4:0]  shamt_in,//移位量
    input wire [31:0] pc_in,   //当前指令自身 PC
    //预测信息
    input wire        pred_valid_in, //IF阶段BTB是否命中
    input wire        pred_taken_in, //预测是否跳转
    input wire [31:0] pred_target_in,//预测目标地址
    //控制信号
    input wire        RegDst_in,   //1=rd，0=rt
    input wire        ALUSrc_in,   //1=imm，0=rt值
    input wire [3:0]  ALUCtrl_in,  //ALU运算控制码
    input wire        MemRead_in,  //读数据存储器
    input wire        MemWrite_in, //写数据存储器
    input wire        Branch_in,   //是否是分支
    input wire        BranchNE_in, //0=beq，1=bne
    input wire        RegWrite_in, //是否写寄存器堆
    input wire        MemToReg_in, //1=mem_out(lw)，0=ALU结果
    input  wire        HiLoWrite_in,//是否写HI/LO
    input  wire [1:0]  HiLoOp_in,   //类型
    input  wire        MFHI_in,
    input  wire        MFLO_in,

    output reg  [31:0] pc4_out,
    output reg  [31:0] rd1_out,
    output reg  [31:0] rd2_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rs_out,
    output reg  [4:0]  rt_out,
    output reg  [4:0]  rd_out,
    output reg  [4:0]  shamt_out,   //移位量
    //预测信息
    output reg  [31:0] pc_out,         //当前指令PC
    output reg         pred_valid_out, //预测是否有效
    output reg         pred_taken_out, //预测是否跳转
    output reg  [31:0] pred_target_out,//预测目标
    //控制信号
    output reg         RegDst_out,
    output reg         ALUSrc_out,
    output reg  [3:0]  ALUCtrl_out,
    output reg         MemRead_out,
    output reg         MemWrite_out,
    output reg         Branch_out,
    output reg         BranchNE_out,
    output reg         RegWrite_out,
    output reg         MemToReg_out,

    output reg         HiLoWrite_out,
    output reg  [1:0]  HiLoOp_out,
    output reg         MFHI_out,
    output reg         MFLO_out
);
    always @(posedge clk) begin
        //复位
        if (rst) begin
            pc4_out   <= 0;
            rd1_out   <= 0;
            rd2_out   <= 0;
            imm_out   <= 0;
            rs_out    <= 0;
            rt_out    <= 0;
            rd_out    <= 0;
            shamt_out <= 0;
            pc_out          <= 0;
            pred_valid_out  <= 1'b0;
            pred_taken_out  <= 1'b0;
            pred_target_out <= 0;
            RegDst_out   <= 0;
            ALUSrc_out   <= 0;
            ALUCtrl_out  <= 0;
            MemRead_out  <= 0;
            MemWrite_out <= 0;
            Branch_out   <= 0;
            BranchNE_out <= 0;
            RegWrite_out <= 0;
            MemToReg_out <= 0;
            HiLoWrite_out <= 0;
            HiLoOp_out    <= 0;
            MFHI_out      <= 0;
            MFLO_out      <= 0;

        //flush
        end else if (flush) begin
            pc4_out   <= 0;
            rd1_out   <= 0;
            rd2_out   <= 0;
            imm_out   <= 0;
            rs_out    <= 0;
            rt_out    <= 0;
            rd_out    <= 0;
            shamt_out <= 0;
            pc_out          <= 0;
            pred_valid_out  <= 1'b0;
            pred_taken_out  <= 1'b0;
            pred_target_out <= 0;
            RegDst_out   <= 0;
            ALUSrc_out   <= 0;
            ALUCtrl_out  <= 0;
            MemRead_out  <= 0;
            MemWrite_out <= 0;
            Branch_out   <= 0;
            BranchNE_out <= 0;
            RegWrite_out <= 0;
            MemToReg_out <= 0;
            HiLoWrite_out <= 0;
            HiLoOp_out    <= 0;
            MFHI_out      <= 0;
            MFLO_out      <= 0;
        end else begin
            pc4_out   <= pc4_in;
            rd1_out   <= rd1_in;
            rd2_out   <= rd2_in;
            imm_out   <= imm_in;
            rs_out    <= rs_in;
            rt_out    <= rt_in;
            rd_out    <= rd_in;
            shamt_out <= shamt_in;

            pc_out          <= pc_in;
            pred_valid_out  <= pred_valid_in;
            pred_taken_out  <= pred_taken_in;
            pred_target_out <= pred_target_in;

            RegDst_out   <= RegDst_in;
            ALUSrc_out   <= ALUSrc_in;
            ALUCtrl_out  <= ALUCtrl_in;
            MemRead_out  <= MemRead_in;
            MemWrite_out <= MemWrite_in;
            Branch_out   <= Branch_in;
            BranchNE_out <= BranchNE_in;
            RegWrite_out <= RegWrite_in;
            MemToReg_out <= MemToReg_in;

            HiLoWrite_out <= HiLoWrite_in;
            HiLoOp_out    <= HiLoOp_in;
            MFHI_out      <= MFHI_in;
            MFLO_out      <= MFLO_in;
        end
    end

endmodule



