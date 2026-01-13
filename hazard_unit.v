`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:08:30
// Design Name: 
// Module Name: hazard_unit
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



module hazard_unit (
    input wire       ID_EX_MemRead,//来自ID/EX：上一条指令是否是lw
    input wire [4:0] ID_EX_rt,     //lw的目的寄存器号
    input wire [4:0] IF_ID_rs,     //来自IF/ID：当前译码指令源寄存器rs
    input wire [4:0] IF_ID_rt,     //当前译码指令源寄存器rt

    output reg PCWrite,    //控制PC是否更新 =1正常更新 =0stall
    output reg IF_IDWrite, //控制IF/ID是否更新
    output reg ControlStall//控制信号气泡 =1ID阶段产生的控制信号清零 =0正常
);

    always @(*) begin
        //默认情况
        PCWrite      = 1'b1;
        IF_IDWrite   = 1'b1;
        ControlStall = 1'b0;

        //检测load-use冒险：
        if ( ID_EX_MemRead &&
            ((ID_EX_rt == IF_ID_rs) || (ID_EX_rt == IF_ID_rt)) &&
            (ID_EX_rt != 5'd0) ) begin
            //触发stall
            PCWrite      = 1'b0;
            IF_IDWrite   = 1'b0;
            ControlStall = 1'b1;
        end
    end

endmodule





