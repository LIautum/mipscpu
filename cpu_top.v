`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/03 00:13:01
// Design Name: 
// Module Name: cpu_top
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


module cpu_top(
    input wire clk,//时钟
    input wire rst,//复位

    output wire [31:0] dbg_pc,       //当前取指PC
    output wire [31:0] dbg_if_instr  //IF/ID寄存器中的指令
);

    localparam integer IMEM_DEPTH = 1024;
    localparam integer DMEM_DEPTH = 1024;
    localparam [8*64-1:0] IMEM_MEMFILE = "prog.hex";

    // IF阶段
    wire [31:0] PC;//取指地址
    reg  [31:0] nextPC;

    wire [31:0] instr_f;//IF 阶段从imem读出来的指令
    wire [31:0] pc4_f = PC + 32'd4;

    //stall/flush信号
    
    wire PCWrite;//=0：PC 不更新
    wire IF_IDWrite;//=0：IF/ID寄存器不更新
    reg  IF_IDFlush;//=1：把IF/ID清成 NOP
    //PC寄存器
    pc u_pc(
        .clk(clk),
        .rst(rst),
        .PCWrite(PCWrite),
        .nextPC(nextPC),
        .PC(PC)
    );
    //指令存储器
    imem u_imem(
        .addr(PC),
        .instr(instr_f)
    );

    //分支预测器
    wire pred_valid_f;//IF预测：BTB是否命中
    wire pred_taken_f;//IF预测：是否预测跳转
    wire [31:0] pred_target_f;// IF 预测：预测 taken 时的目标地址

    wire        bpu_update_en;//=1：EX阶段执行分支指令，更新predictor
    wire [31:0] bpu_update_pc;//分支指令的PC
    wire        bpu_actual_taken;//真实是否 taken
    wire [31:0] bpu_actual_target;//真实目标地址

    //分支预测模块
    bpu_btb #(.ENTRIES(64), .INDEX_BITS(6)) u_bpu(
        .clk(clk),
        .rst(rst),
        //IF 阶段查询
        .pc_f(PC),
        .pred_valid(pred_valid_f),
        .pred_taken(pred_taken_f),
        .pred_target(pred_target_f),
        //EX阶段更新
        .update_en(bpu_update_en),
        .update_pc(bpu_update_pc),
        .actual_taken(bpu_actual_taken),
        .actual_target(bpu_actual_target)
    );

    //IF 阶段预测nextPC：若BTB命中且预测taken下一条取 pred_target_f；否则：顺序取 pc+4
    wire [31:0] pc_pred_f = (pred_valid_f && pred_taken_f) ? pred_target_f : pc4_f;

    // IF/ID流水寄存器
    wire [31:0] IF_ID_instr;//IF/ID中保存的指令
    wire [31:0] IF_ID_pc4;//IF/ID中保存的 pc+4

    wire [31:0] IF_ID_pc;  //指令本身的PC
    wire        IF_ID_pred_valid; //IF时BTB是否命中
    wire        IF_ID_pred_taken; //IF时是否预测跳转
    wire [31:0] IF_ID_pred_target;//IF时预测的目标

    if_id_reg u_if_id(
        .clk(clk),
        .rst(rst),
        .write_en(IF_IDWrite),  //stall时禁止更新
        .flush(IF_IDFlush),     //flush时清零插 NOP

        .instr_in(instr_f),
        .pc4_in(pc4_f),

        .pc_in(PC),
        .pred_valid_in(pred_valid_f),
        .pred_taken_in(pred_taken_f),
        .pred_target_in(pred_target_f),

        .instr_out(IF_ID_instr),
        .pc4_out(IF_ID_pc4),

        .pc_out(IF_ID_pc),
        .pred_valid_out(IF_ID_pred_valid),
        .pred_taken_out(IF_ID_pred_taken),
        .pred_target_out(IF_ID_pred_target)
    );

    assign dbg_pc       = PC;
    assign dbg_if_instr = IF_ID_instr;

    //ID阶段
    wire [5:0] opcode = IF_ID_instr[31:26]; //操作码
    wire [4:0] rs     = IF_ID_instr[25:21]; //源寄存器1编号
    wire [4:0] rt     = IF_ID_instr[20:16]; //源寄存器2/或I型目的寄存器
    wire [4:0] rd     = IF_ID_instr[15:11]; //R型目的寄存器
    wire [4:0] shamt  = IF_ID_instr[10:6];  //移位量
    wire [5:0] funct  = IF_ID_instr[5:0];   //R型功能码
    wire [15:0] imm16 = IF_ID_instr[15:0];  //立即数
    wire [25:0] jidx  = IF_ID_instr[25:0];  //jump目标索引

    //立即数扩展
    wire [31:0] imm_ext =
        (opcode == 6'h0c || opcode == 6'h0d || opcode == 6'h0e) ?{16'b0, imm16} : {{16{imm16[15]}}, imm16};

    //写回阶段会写寄存器
    wire        WB_RegWrite;//写寄存器使能
    wire [4:0]  WB_wa;      //写寄存器编号
    wire [31:0] WB_wd;      //写入数据

    wire [31:0] reg_rd1, reg_rd2; //regfile读出的两个源操作数

    regfile u_rf(
        .clk(clk),
        .rst(rst),
        .ra1(rs),
        .ra2(rt),
        .rd1(reg_rd1),
        .rd2(reg_rd2), 
        .we(WB_RegWrite),
        .wa(WB_wa),
        .wd(WB_wd)
    );

    //根据 opcode/funct产生控制信号
    wire        c_RegDst;    //目的寄存器选rd还是rt
    wire        c_ALUSrc;    //ALU第二操作数来自寄存器还是立即数
    wire [3:0]  c_ALUCtrl;   //ALU操作类型

    wire        c_MemRead;   //lw：读数据存储器
    wire        c_MemWrite;  //sw：写数据存储器
    wire        c_Branch;    //分支指令
    wire        c_BranchNE;  //0=beq，1=bne
    wire        c_Jump;      //跳转

    wire        c_RegWrite;  //是否写回寄存器
    wire        c_MemToReg;  //写回数据来自 mem 还是 alu

    wire        c_HiLoWrite; //是否写 HI/LO
    wire [1:0]  c_HiLoOp;    //00 mult, 01 multu, 10 div, 11 divu
    wire        c_MFHI;      //把 HI 读出来写寄存器
    wire        c_MFLO;      //把 LO 读出来写寄存器

    control_unit u_ctrl(
        .opcode(opcode),
        .funct(funct),
        .RegDst(c_RegDst),
        .ALUSrc(c_ALUSrc),
        .ALUCtrl(c_ALUCtrl),
        .MemRead(c_MemRead),
        .MemWrite(c_MemWrite),
        .Branch(c_Branch),
        .BranchNE(c_BranchNE),
        .Jump(c_Jump),
        .RegWrite(c_RegWrite),
        .MemToReg(c_MemToReg),

        .HiLoWrite(c_HiLoWrite),
        .HiLoOp(c_HiLoOp),
        .MFHI(c_MFHI),
        .MFLO(c_MFLO)
    );

    // hazard_unit
    wire        ID_EX_MemRead; //ID/EX中指令是否为lw
    wire [4:0]  ID_EX_rt;      //ID/EX中lw的目的寄存器
    wire        ControlStall;  //需要插入bubble的标志

    hazard_unit u_haz(
        .ID_EX_MemRead(ID_EX_MemRead),
        .ID_EX_rt(ID_EX_rt),
        .IF_ID_rs(rs),
        .IF_ID_rt(rt),
        .PCWrite(PCWrite),         //=0：停 PC
        .IF_IDWrite(IF_IDWrite),   //=0：停 IF/ID
        .ControlStall(ControlStall)//=1：把控制信号清零
    );

    //Jump目标地址
    wire [31:0] jump_target = {IF_ID_pc4[31:28], jidx, 2'b00};

    //清零控制信号
    wire        RegDst   = ControlStall ? 1'b0    : c_RegDst;
    wire        ALUSrc   = ControlStall ? 1'b0    : c_ALUSrc;
    wire [3:0]  ALUCtrl  = ControlStall ? 4'b0010 : c_ALUCtrl;
    wire        MemRead  = ControlStall ? 1'b0    : c_MemRead;
    wire        MemWrite = ControlStall ? 1'b0    : c_MemWrite;
    wire        Branch   = ControlStall ? 1'b0    : c_Branch;
    wire        BranchNE = ControlStall ? 1'b0    : c_BranchNE;
    wire        Jump     = ControlStall ? 1'b0    : c_Jump;
    wire        RegWrite = ControlStall ? 1'b0    : c_RegWrite;
    wire        MemToReg = ControlStall ? 1'b0    : c_MemToReg;
    //HI/LO控制在stall时清零
    wire        HiLoWrite = ControlStall ? 1'b0 : c_HiLoWrite;
    wire [1:0]  HiLoOp    = ControlStall ? 2'b0 : c_HiLoOp;
    wire        MFHI      = ControlStall ? 1'b0 : c_MFHI;
    wire        MFLO      = ControlStall ? 1'b0 : c_MFLO;

    //ID/EX
    reg  ID_EX_Flush;   //=1：清空ID/EX，用于分支预测纠错/跳转冲刷

    wire [31:0] ID_EX_pc4, ID_EX_rd1, ID_EX_rd2, ID_EX_imm; //EX需要的数据
    wire [4:0]  ID_EX_rs, ID_EX_rt_w, ID_EX_rd, ID_EX_shamt; //EX需要的寄存器号等

    wire [31:0] ID_EX_pc;         //分支指令PC，用于更新 BPU
    wire        ID_EX_pred_valid; //当时预测是否命中 BTB
    wire        ID_EX_pred_taken; //当时预测是否跳转
    wire [31:0] ID_EX_pred_target;//当时预测目标

    //EX阶段控制信号
    wire        ID_EX_RegDst, ID_EX_ALUSrc;
    wire [3:0]  ID_EX_ALUCtrl;
    wire        ID_EX_MemWrite, ID_EX_Branch, ID_EX_BranchNE;
    wire        ID_EX_RegWrite, ID_EX_MemToReg;

    wire        ID_EX_HiLoWrite;
    wire [1:0]  ID_EX_HiLoOp;
    wire        ID_EX_MFHI, ID_EX_MFLO;

    assign ID_EX_rt = ID_EX_rt_w;

    id_ex_reg u_id_ex(
        .clk(clk),
        .rst(rst),
        .flush(ID_EX_Flush),

        .pc4_in(IF_ID_pc4),
        .rd1_in(reg_rd1),
        .rd2_in(reg_rd2),
        .imm_in(imm_ext),
        .rs_in(rs),
        .rt_in(rt),
        .rd_in(rd),
        .shamt_in(shamt),

        .pc_in(IF_ID_pc),
        .pred_valid_in(IF_ID_pred_valid),
        .pred_taken_in(IF_ID_pred_taken),
        .pred_target_in(IF_ID_pred_target),

        .RegDst_in(RegDst),
        .ALUSrc_in(ALUSrc),
        .ALUCtrl_in(ALUCtrl),
        .MemRead_in(MemRead),
        .MemWrite_in(MemWrite),
        .Branch_in(Branch),
        .BranchNE_in(BranchNE),
        .RegWrite_in(RegWrite),
        .MemToReg_in(MemToReg),

        .HiLoWrite_in(HiLoWrite),
        .HiLoOp_in(HiLoOp),
        .MFHI_in(MFHI),
        .MFLO_in(MFLO),

        .pc4_out(ID_EX_pc4),
        .rd1_out(ID_EX_rd1),
        .rd2_out(ID_EX_rd2),
        .imm_out(ID_EX_imm),
        .rs_out(ID_EX_rs),
        .rt_out(ID_EX_rt_w),
        .rd_out(ID_EX_rd),
        .shamt_out(ID_EX_shamt),

        .pc_out(ID_EX_pc),
        .pred_valid_out(ID_EX_pred_valid),
        .pred_taken_out(ID_EX_pred_taken),
        .pred_target_out(ID_EX_pred_target),

        .RegDst_out(ID_EX_RegDst),
        .ALUSrc_out(ID_EX_ALUSrc),
        .ALUCtrl_out(ID_EX_ALUCtrl),
        .MemRead_out(ID_EX_MemRead),
        .MemWrite_out(ID_EX_MemWrite),
        .Branch_out(ID_EX_Branch),
        .BranchNE_out(ID_EX_BranchNE),
        .RegWrite_out(ID_EX_RegWrite),
        .MemToReg_out(ID_EX_MemToReg),

        .HiLoWrite_out(ID_EX_HiLoWrite),
        .HiLoOp_out(ID_EX_HiLoOp),
        .MFHI_out(ID_EX_MFHI),
        .MFLO_out(ID_EX_MFLO)
    );

    // EX阶段与forwarding
    wire [1:0] ForwardA, ForwardB;  // 前递选择信号（00/10/01）

    wire        EX_MEM_RegWrite; // EX/MEM 阶段是否会写寄存器（用于前递判断）
    wire [4:0]  EX_MEM_rd;       // EX/MEM 阶段写回的目的寄存器号
    wire        MEM_WB_RegWrite; // MEM/WB 阶段是否会写寄存器
    wire [4:0]  MEM_WB_rd;       // MEM/WB 阶段目的寄存器号

    forwarding_unit u_fwd(
        .EX_MEM_RegWrite(EX_MEM_RegWrite),
        .EX_MEM_rd(EX_MEM_rd),
        .MEM_WB_RegWrite(MEM_WB_RegWrite),
        .MEM_WB_rd(MEM_WB_rd),
        .ID_EX_rs(ID_EX_rs),
        .ID_EX_rt(ID_EX_rt_w),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    reg [31:0] ex_opA;      //ALU操作数A
    reg [31:0] ex_opB_raw;  //ALU操作数B
    wire [31:0] EX_MEM_alu_out; //EX/MEM中保存的ALU结果

    // 前递选择：00：来自 ID/EX 10：来自 EX/MEM  01：来自 WB
    always @(*) begin
        // A 端前递
        case (ForwardA)
            2'b00: ex_opA = ID_EX_rd1;
            2'b10: ex_opA = EX_MEM_alu_out;
            2'b01: ex_opA = WB_wd;
            default: ex_opA = ID_EX_rd1;
        endcase
        case (ForwardB)
            2'b00: ex_opB_raw = ID_EX_rd2;
            2'b10: ex_opB_raw = EX_MEM_alu_out;
            2'b01: ex_opB_raw = WB_wd;
            default: ex_opB_raw = ID_EX_rd2;
        endcase
    end

    wire [31:0] ex_opB = (ID_EX_ALUSrc) ? ID_EX_imm : ex_opB_raw;

    //分支判定
    wire        equal_ex        = (ex_opA == ex_opB_raw);
    wire        branch_taken_ex = ID_EX_Branch &&
                                 (( equal_ex && ~ID_EX_BranchNE) ||
                                  (~equal_ex &&  ID_EX_BranchNE));
    wire [31:0] branch_target_ex = ID_EX_pc4 + (ID_EX_imm << 2);

    // dest_ex：这条指令最终写哪个寄存器
    // R 型：写 rd；I 型：写 rt
    wire [4:0] dest_ex = (ID_EX_RegDst) ? ID_EX_rd : ID_EX_rt_w;

    reg [31:0] HI, LO;
    //乘法
    wire signed [63:0] mult_p_signed   = $signed(ex_opA) * $signed(ex_opB_raw);
    wire        [63:0] mult_p_unsigned = ex_opA * ex_opB_raw;
    //除法
    wire signed [31:0] div_q_signed = (ex_opB_raw != 0) ? ($signed(ex_opA) / $signed(ex_opB_raw)) : 32'sd0;
    wire signed [31:0] div_r_signed = (ex_opB_raw != 0) ? ($signed(ex_opA) % $signed(ex_opB_raw)) : 32'sd0;
    wire [31:0] div_q_unsigned = (ex_opB_raw != 0) ? (ex_opA / ex_opB_raw) : 32'd0;
    wire [31:0] div_r_unsigned = (ex_opB_raw != 0) ? (ex_opA % ex_opB_raw) : 32'd0;

    always @(posedge clk) begin
        if (rst) begin
            HI <= 32'b0;
            LO <= 32'b0;
        end else if (ID_EX_HiLoWrite) begin
            case (ID_EX_HiLoOp)
                2'b00: begin //mult
                    HI <= mult_p_signed[63:32];
                    LO <= mult_p_signed[31:0];
                end
                2'b01: begin //multu
                    HI <= mult_p_unsigned[63:32];
                    LO <= mult_p_unsigned[31:0];
                end
                2'b10: begin //div
                    if (ex_opB_raw != 0) begin
                        LO <= div_q_signed;
                        HI <= div_r_signed;
                    end
                end
                2'b11: begin //divu
                    if (ex_opB_raw != 0) begin
                        LO <= div_q_unsigned;
                        HI <= div_r_unsigned;
                    end
                end
            endcase
        end
    end

    wire [31:0] alu_core_y;  //ALU结果
    alu u_alu(
        .a(ex_opA),
        .b(ex_opB),
        .shamt(ID_EX_shamt),
        .alu_ctrl(ID_EX_ALUCtrl),
        .y(alu_core_y)
    );

    //如果是mfhi/mflo：结果来自 HI/LO，否则来自普通 ALU
    wire [31:0] alu_y_ex = (ID_EX_MFHI) ? HI :
                           (ID_EX_MFLO) ? LO :
                                         alu_core_y;

    //分支预测判错
    //实际下一条PC
    wire [31:0] actual_next_ex = branch_taken_ex ? branch_target_ex : ID_EX_pc4;
    //预测下一条PC
    wire [31:0] pred_next_ex   = (ID_EX_pred_valid && ID_EX_pred_taken) ? ID_EX_pred_target : ID_EX_pc4;
    //比较是否预测错
    wire mispredict_ex = ID_EX_Branch && (pred_next_ex != actual_next_ex);
    //BPU更新
    assign bpu_update_en     = ID_EX_Branch;       //是分支jiu就更新
    assign bpu_update_pc     = ID_EX_pc;           //分支指令PC
    assign bpu_actual_taken  = branch_taken_ex;    //实际是否跳转
    assign bpu_actual_target = branch_target_ex;   //实际目标

    //EX/MEM
    wire [31:0] EX_MEM_store_data;
    wire        EX_MEM_MemRead, EX_MEM_MemWrite, EX_MEM_MemToReg;
    ex_mem_reg u_ex_mem(
        .clk(clk),
        .rst(rst),

        .alu_out_in(alu_y_ex),
        .store_data_in(ex_opB_raw),
        .rd_in(dest_ex),
        
        .pc_in(ID_EX_pc),
        .pc_out(EX_MEM_pc),
        
        .MemRead_in(ID_EX_MemRead),
        .MemWrite_in(ID_EX_MemWrite),
        .RegWrite_in(ID_EX_RegWrite),
        .MemToReg_in(ID_EX_MemToReg),

        .alu_out_out(EX_MEM_alu_out),
        .store_data_out(EX_MEM_store_data),
        .rd_out(EX_MEM_rd),

        .MemRead_out(EX_MEM_MemRead),
        .MemWrite_out(EX_MEM_MemWrite),
        .RegWrite_out(EX_MEM_RegWrite),
        .MemToReg_out(EX_MEM_MemToReg)
    );

    // MEM
    wire [31:0] mem_rdata;
    dmem #(.DEPTH(DMEM_DEPTH)) u_dmem(
        .clk(clk),
        .MemRead(EX_MEM_MemRead),
        .MemWrite(EX_MEM_MemWrite),
        .addr(EX_MEM_alu_out),
        .wdata(EX_MEM_store_data),
        .rdata(mem_rdata)
    );

    //MEM/WB
    wire [31:0] MEM_WB_mem_out;
    wire [31:0] MEM_WB_alu_out;
    wire        MEM_WB_MemToReg;

    mem_wb_reg u_mem_wb(
        .clk(clk),
        .rst(rst),

        .mem_out_in(mem_rdata),
        .alu_out_in(EX_MEM_alu_out),
        .rd_in(EX_MEM_rd),
        
        .pc_in(EX_MEM_pc),
        .pc_out(MEM_WB_pc),
        
        .RegWrite_in(EX_MEM_RegWrite),
        .MemToReg_in(EX_MEM_MemToReg),

        .mem_out_out(MEM_WB_mem_out),
        .alu_out_out(MEM_WB_alu_out),
        .rd_out(MEM_WB_rd),

        .RegWrite_out(MEM_WB_RegWrite),
        .MemToReg_out(MEM_WB_MemToReg)
    );

    //WB
    assign WB_RegWrite = MEM_WB_RegWrite; //是否写
    assign WB_wa       = MEM_WB_rd;       //写目标寄存器
    assign WB_wd       = (MEM_WB_MemToReg) ? MEM_WB_mem_out : MEM_WB_alu_out; //写入数据

    reg ID_EX_Flush_reg;

    always @(*) begin
        IF_IDFlush  = 1'b0;
        ID_EX_Flush = 1'b0;

        //分支预测错误
        if (mispredict_ex) begin
            nextPC      = actual_next_ex;
            IF_IDFlush  = 1'b1;
            ID_EX_Flush = 1'b1;

        //jump
        end else if (Jump) begin
            nextPC      = jump_target;
            IF_IDFlush  = 1'b1;
            ID_EX_Flush = 1'b1;

        //默认
        end else begin
            nextPC      = pc_pred_f;
        end
    end

endmodule





