`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:06:39
// Design Name: 
// Module Name: control_unit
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


module control_unit (
    input  wire [5:0] opcode,//指令高6位
    input  wire [5:0] funct, //R型指令低6位

    output reg RegDst,//目的寄存器选择 =1：写 rd = 0：写 rt
    output reg ALUSrc,//ALU第二个操作数选择：=1立即数 =0 rt
    output reg  [3:0]  ALUCtrl,//ALU控制码
    // dmem控制
    output reg MemRead, // =1：读数据存储器
    output reg MemWrite,// =1：写数据存储器

    // 分支/跳转控制
    output reg Branch,  // =1：为分支指令
    output reg BranchNE,// =0：beq  =1：bne
    output reg Jump,    // =1：表示j指令

    // 寄存器写回控制
    output reg RegWrite,// =1：写寄存器堆
    output reg MemToReg,//写回数据选择：=1从内存读出的数据 =0从ALU结果写回

    //HI/LO与mfhi/mflo控制
    output reg        HiLoWrite,//=1：mult/div指令要写 HI/LO
    output reg [1:0]  HiLoOp,   //mult/div类型编码：00 mult 01 multu 10 div 11 divu
    output reg         MFHI,    // =1：mfhi指令
    output reg         MFLO     // =1：mflo指令
);

    //opcode常量
    localparam OP_RTYPE = 6'h00;//R型
    localparam OP_ADDI  = 6'h08;//addi
    localparam OP_ADDIU = 6'h09;//addiu
    localparam OP_ANDI  = 6'h0c;//andi
    localparam OP_ORI   = 6'h0d;//ori
    localparam OP_XORI  = 6'h0e;//xori
    localparam OP_SLTI  = 6'h0a;//slti
    localparam OP_SLTIU = 6'h0b;//sltiu
    localparam OP_LUI   = 6'h0f;//lui
    localparam OP_LW    = 6'h23;//lw
    localparam OP_SW    = 6'h2b;//sw
    localparam OP_BEQ   = 6'h04;//beq
    localparam OP_BNE   = 6'h05;//bne
    localparam OP_J     = 6'h02;//j
    //funct常量
    localparam F_ADD   = 6'h20;//add
    localparam F_SUB   = 6'h22;//sub
    localparam F_AND   = 6'h24;//and
    localparam F_OR    = 6'h25;//or
    localparam F_XOR   = 6'h26;//xor
    localparam F_NOR   = 6'h27;//nor
    localparam F_SLT   = 6'h2a;//slt
    localparam F_SLTU  = 6'h2b;//sltu
    localparam F_SLL   = 6'h00;//sll
    localparam F_SRL   = 6'h02;//srl
    localparam F_SRA   = 6'h03;//sra

    localparam F_MULT  = 6'h18;//mult
    localparam F_MULTU = 6'h19;//multu
    localparam F_DIV   = 6'h1a;//div
    localparam F_DIVU  = 6'h1b;//divu
    localparam F_MFHI  = 6'h10;//mfhi
    localparam F_MFLO  = 6'h12;//mflo
    
    //ALUCtrl常量
    localparam ALU_AND  = 4'b0000;
    localparam ALU_OR   = 4'b0001;
    localparam ALU_ADD  = 4'b0010;
    localparam ALU_XOR  = 4'b0011;
    localparam ALU_NOR  = 4'b0100;
    localparam ALU_SLTU = 4'b0101;
    localparam ALU_SUB  = 4'b0110;
    localparam ALU_SLT  = 4'b0111;
    localparam ALU_SLL  = 4'b1000;
    localparam ALU_SRL  = 4'b1001;
    localparam ALU_SRA  = 4'b1010;
    localparam ALU_LUI  = 4'b1011;

    always @(*) begin
        RegDst    = 1'b0;
        ALUSrc    = 1'b0;
        ALUCtrl   = ALU_ADD;

        MemRead   = 1'b0;
        MemWrite  = 1'b0;
        Branch    = 1'b0;
        BranchNE  = 1'b0;
        Jump      = 1'b0;

        RegWrite  = 1'b0;
        MemToReg  = 1'b0;
        HiLoWrite = 1'b0;
        HiLoOp    = 2'b00;
        MFHI      = 1'b0;
        MFLO      = 1'b0;
        //根据opcode决定指令类型
        case (opcode)
            //R型指令
            OP_RTYPE: begin
                RegDst   = 1'b1;//目的寄存器 = rd
                RegWrite = 1'b1;

                case (funct)
                    F_ADD : ALUCtrl = ALU_ADD;
                    F_SUB : ALUCtrl = ALU_SUB;
                    F_AND : ALUCtrl = ALU_AND;
                    F_OR  : ALUCtrl = ALU_OR;
                    F_XOR : ALUCtrl = ALU_XOR;
                    F_NOR : ALUCtrl = ALU_NOR;
                    F_SLT : ALUCtrl = ALU_SLT;
                    F_SLTU: ALUCtrl = ALU_SLTU;
                    F_SLL : ALUCtrl = ALU_SLL;
                    F_SRL : ALUCtrl = ALU_SRL;
                    F_SRA : ALUCtrl = ALU_SRA;

                    //HI/LO类指令
                    F_MULT: begin
                        RegWrite  = 1'b0;     //不写 rd
                        HiLoWrite = 1'b1;     //允许写HI/LO
                        HiLoOp    = 2'b00;    //mult
                    end
                    F_MULTU: begin
                        RegWrite  = 1'b0;
                        HiLoWrite = 1'b1;
                        HiLoOp    = 2'b01;
                    end
                    F_DIV: begin
                        RegWrite  = 1'b0;
                        HiLoWrite = 1'b1;
                        HiLoOp    = 2'b10;
                    end
                    F_DIVU: begin
                        RegWrite  = 1'b0;
                        HiLoWrite = 1'b1;
                        HiLoOp    = 2'b11;
                    end

                    //读HI/LO指令
                    F_MFHI: begin
                        MFHI = 1'b1;
                    end
                    F_MFLO: begin
                        MFLO = 1'b1;
                    end

                    default: begin
                        RegWrite = 1'b0;
                        ALUCtrl  = ALU_ADD;
                    end
                endcase
            end

            //I型 写 rt
            OP_ADDI : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_ADD;
            end

            OP_ADDIU: begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_ADD;
            end

            OP_ANDI : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_AND;
            end

            OP_ORI  : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_OR;
            end

            OP_XORI : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_XOR;
            end

            OP_SLTI : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_SLT;
            end

            OP_SLTIU: begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_SLTU;
            end

            OP_LUI  : begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUCtrl  = ALU_LUI;
            end

            //访存
            OP_LW   : begin
                ALUSrc   = 1'b1;
                MemRead  = 1'b1;
                RegWrite = 1'b1;
                MemToReg = 1'b1;
                ALUCtrl  = ALU_ADD;
            end

            OP_SW   : begin
                ALUSrc   = 1'b1;
                MemWrite = 1'b1;
                ALUCtrl  = ALU_ADD;
            end

            //分支
            OP_BEQ  : begin
                Branch   = 1'b1;      //表明分支
                BranchNE = 1'b0;
                ALUCtrl  = ALU_SUB;
            end

            OP_BNE  : begin
                Branch   = 1'b1;
                BranchNE = 1'b1;
                ALUCtrl  = ALU_SUB;
            end

            //j
            OP_J    : begin
                Jump = 1'b1;
            end

            // 默认：NOP
            default: begin end
        endcase
    end

endmodule






