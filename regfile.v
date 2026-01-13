`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:03:14
// Design Name: 
// Module Name: regfile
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

module regfile (
    input wire clk,
    input wire rst,
    
    input  wire [4:0]  ra1,//读地址1（rs）
    input  wire [4:0]  ra2,//读地址2（rt）
    output wire [31:0] rd1,//读数据1
    output wire [31:0] rd2,//读数据2

    input wire        we,//写使能 =1本周期要写寄存器
    input wire [4:0]  wa,//写地址
    input wire [31:0] wd //写数据
);
    reg [31:0] rf[0:31];
    integer i;

    //写回旁路
    wire bypass1 = we && (wa != 5'd0) && (wa == ra1);
    wire bypass2 = we && (wa != 5'd0) && (wa == ra2);

    //组合读逻辑
    assign rd1 = (ra1 == 5'd0) ? 32'b0 : (bypass1 ? wd : rf[ra1]);
    assign rd2 = (ra2 == 5'd0) ? 32'b0 : (bypass2 ? wd : rf[ra2]);

    //同步写逻辑
    always @(posedge clk) begin
        if (rst) begin
            //复位
            for (i=0; i<32; i=i+1)
                rf[i] <= 32'b0;
        end else begin
            if (we && (wa != 5'd0))
                rf[wa] <= wd;
            rf[0] <= 32'b0;
        end
    end

endmodule



