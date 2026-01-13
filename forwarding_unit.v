`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:10:37
// Design Name: 
// Module Name: forwarding_unit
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

module forwarding_unit (
    input wire        EX_MEM_RegWrite,//EX/MEM阶段指令是否会写寄存器
    input wire [4:0]  EX_MEM_rd,      //目的寄存器号
    input wire        MEM_WB_RegWrite,//MEM/WB阶段指令是否会写寄存器
    input wire [4:0]  MEM_WB_rd,      //目的寄存器号
    input wire [4:0]  ID_EX_rs,       //当前EX阶段指令的rs
    input wire [4:0]  ID_EX_rt,       //rt
    output reg  [1:0]  ForwardA,      //给ALU A的前递选择
    output reg  [1:0]  ForwardB       //给ALU B的前递选择
);

    always @(*) begin
        //默认
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // EX hazard
        //A端：当前指令读rs
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'd0) && (EX_MEM_rd == ID_EX_rs))
            ForwardA = 2'b10;
        //B端：当前指令读rt
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'd0) && (EX_MEM_rd == ID_EX_rt))
            ForwardB = 2'b10;

        //MEM hazard
        if (MEM_WB_RegWrite && (MEM_WB_rd != 5'd0) &&
            !(EX_MEM_RegWrite && (EX_MEM_rd != 5'd0) && (EX_MEM_rd == ID_EX_rs)) &&
            (MEM_WB_rd == ID_EX_rs))
            ForwardA = 2'b01;
        if (MEM_WB_RegWrite && (MEM_WB_rd != 5'd0) &&
            !(EX_MEM_RegWrite && (EX_MEM_rd != 5'd0) && (EX_MEM_rd == ID_EX_rt)) &&
            (MEM_WB_rd == ID_EX_rt))
            ForwardB = 2'b01;
    end
endmodule




