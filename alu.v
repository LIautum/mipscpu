`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:06:11
// Design Name: 
// Module Name: alu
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


module alu (
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [4:0]  shamt,   //移位量
    input wire [3:0]  alu_ctrl,//运算选择控制码
    output reg  [31:0] y       //输出结果
);
    localparam ALU_AND  = 4'b0000; //a&b
    localparam ALU_OR   = 4'b0001; //a|b
    localparam ALU_ADD  = 4'b0010; //a+b
    localparam ALU_XOR  = 4'b0011; //a^b
    localparam ALU_NOR  = 4'b0100; //~(a|b)
    localparam ALU_SLTU = 4'b0101; //(a<b)?1:0
    localparam ALU_SUB  = 4'b0110; //a-b
    localparam ALU_SLT  = 4'b0111; //(signed(a)<signed(b))?1:0
    localparam ALU_SLL  = 4'b1000; //b << shamt
    localparam ALU_SRL  = 4'b1001; //b >> shamt
    localparam ALU_SRA  = 4'b1010; //signed(b) >>> shamt
    localparam ALU_LUI  = 4'b1011; //b << 16
    always @(*) begin
        case (alu_ctrl)
            ALU_AND:  y = a & b;
            ALU_OR :  y = a | b;
            ALU_XOR:  y = a ^ b;
            ALU_NOR:  y = ~(a | b);
            ALU_ADD:  y = a + b;
            ALU_SUB:  y = a - b;

            ALU_SLT:  y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: y = (a < b) ? 32'd1 : 32'd0;
            ALU_SLL:  y = b << shamt;
            ALU_SRL:  y = b >> shamt;
            ALU_SRA:  y = $signed(b) >>> shamt;
            ALU_LUI:  y = b << 16;
            default:  y = 32'b0;
        endcase
    end

endmodule
