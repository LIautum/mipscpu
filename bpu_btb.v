`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/05 22:43:17
// Design Name: 
// Module Name: bpu_btb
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


module bpu_btb #(
    parameter integer ENTRIES    = 64,  //BTB表项数量
    parameter integer INDEX_BITS = 6 
)(
    input wire clk,
    input wire rst,

    //IF阶段查询
    input  wire [31:0] pc_f,       //IF当前取指PC
    output wire        pred_valid, //BTB是否命中
    output wire        pred_taken, //预测是否跳转
    output wire [31:0] pred_target,//预测跳转时目标地址

    //EX阶段更新
    input  wire        update_en,   //=1分支指令，更新predictor
    input  wire [31:0] update_pc,   //分支指令自己的 PC
    input  wire        actual_taken,//实际是否跳转
    input  wire [31:0] actual_target//实际目标地址
);
    localparam integer TAG_BITS = 32 - INDEX_BITS - 2;

    reg                vld    [0:ENTRIES-1];//有效位数组：=1该表项有效
    reg [TAG_BITS-1:0] tag_mem[0:ENTRIES-1];//tag数组：判断这项是否对应当前 PC
    reg [31:0]         tgt_mem[0:ENTRIES-1];//target数组：保存预测目标PC
    reg [1:0]          ctr_mem[0:ENTRIES-1];// 00：强不跳 01：弱不跳 10：弱跳 11：强跳
                                                    
    wire [INDEX_BITS-1:0] idx_f  = pc_f[INDEX_BITS+1:2];
    wire [TAG_BITS-1:0]   tag_f  = pc_f[31:INDEX_BITS+2];

    wire hit_f = vld[idx_f] && (tag_mem[idx_f] == tag_f);//命中条件

    assign pred_valid  = hit_f;//是否命中
    assign pred_taken  = hit_f && (ctr_mem[idx_f] >= 2);//预测是否跳转
    assign pred_target = tgt_mem[idx_f];//预测目标地址

    //EX阶段更新
    wire [INDEX_BITS-1:0] idx_u = update_pc[INDEX_BITS+1:2];
    wire [TAG_BITS-1:0]   tag_u = update_pc[31:INDEX_BITS+2];

    integer i;

    //2bit饱和计数器的加/减函数
    function [1:0] sat_inc(input [1:0] x);
        begin
            case (x)
                2'b00: sat_inc = 2'b01;
                2'b01: sat_inc = 2'b10;
                2'b10: sat_inc = 2'b11;
                2'b11: sat_inc = 2'b11;
            endcase
        end
    endfunction

    function [1:0] sat_dec(input [1:0] x);
        begin
            case (x)
                2'b00: sat_dec = 2'b00;
                2'b01: sat_dec = 2'b00;
                2'b10: sat_dec = 2'b01;
                2'b11: sat_dec = 2'b10;
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            // 位：清空 BTB（全部无效）
            //counter初始化为 01（弱不跳）
            for (i = 0; i < ENTRIES; i = i + 1) begin
                vld[i]     <= 1'b0;
                tag_mem[i] <= {TAG_BITS{1'b0}}; 
                tgt_mem[i] <= 32'b0;
                ctr_mem[i] <= 2'b01;
            end
        end else if (update_en) begin
            if (!vld[idx_u] || (tag_mem[idx_u] != tag_u)) begin
                vld[idx_u]     <= 1'b1;     //标记有效
                tag_mem[idx_u] <= tag_u;    //写入新tag
                ctr_mem[idx_u] <= actual_taken ? 2'b10 : 2'b01;
                if (actual_taken)
                    tgt_mem[idx_u] <= actual_target;

            end else begin
                if (actual_taken) begin
                    ctr_mem[idx_u] <= sat_inc(ctr_mem[idx_u]);
                    tgt_mem[idx_u] <= actual_target;
                end else begin
                    ctr_mem[idx_u] <= sat_dec(ctr_mem[idx_u]);
                end
            end
        end
    end

endmodule


