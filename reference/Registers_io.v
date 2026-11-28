// Transcribed from the original design report, pp. 6–14.

  module PC (
      input clk,
      input reset,
      input [31:0] PC_I,
      input [4:0] stall,
      output reg [31:0] PC_O
  );
      always @(posedge clk or posedge reset) begin
         if(reset)
             begin
                 PC_O <= 1'b0;
             end
         else if(stall[0])
             begin
                 PC_O<=PC_O;
             end
         else
             begin
             PC_O <= PC_I;
             end
     end
 endmodule

 module IF_ID (
     input clk,
     input reset,
     input [31:0] PC_4_I,
     input [31:0] INS_I,
     input [4:0] stall,
     input flush_Branch,
     input flush_IF_ID,
     output reg  [31:0] PC_4_O,
     output reg  [31:0] INS_O
 );
     always @(posedge clk or posedge reset) begin
         if (reset)
             begin
                 PC_4_O<=0;
                 INS_O<=0;
             end
         else if(flush_Branch)
             begin
                 PC_4_O<=0;
                 INS_O<=0;
             end
            else if(flush_IF_ID)
                       begin
                 PC_4_O<=0;
                 INS_O<=0;
             end
         else if (stall[1])
             begin
                 PC_4_O<=PC_4_O;
                 INS_O<=INS_O;
             end
         else if (!stall[1]&&stall[0])
             begin
                 PC_4_O<=0;
                 INS_O<=0;
             end
         else
             begin
                 PC_4_O<=PC_4_I;
                 INS_O<=INS_I;
             end
     end
 endmodule

 module ID_EX (
     input clk,
     input reset,
     input [31:0] PC_4_I,

     input [1:0] PCSrc_I,
     input Branch_I,
     input RegWrite_I,
     input [1:0] RegDst_I,
     input MemRead_I,
     input MemWrite_I,
     input [1:0] MemtoReg_I,
     input ALUSrc1_I,
     input ALUSrc2_I,
     input ExtOp_I,
     input LuOp_I,
     input load_byte_I,
     input [4:0] ALUCtrl_I,
     input [4:0] ID_EX_Rs_I,
     input [4:0] ID_EX_Rt_I,
     input [4:0] ID_EX_Rd_I,
     input [4:0] ID_EX_Shamt_I,
     input [31:0] Rs_data_I,
     input [31:0] Rt_data_I,
     input [31:0] Extop_imm_I,
     input [31:0] Shift_imm_I,

     input [4:0] stall,
     input flush_Branch,

    output reg [31:0] PC_4_O,

    output reg [1:0] PCSrc_O,
    output reg Branch_O,
    output reg RegWrite_O,
    output reg [1:0] RegDst_O,
    output reg MemRead_O,
    output reg MemWrite_O,
    output reg [1:0] MemtoReg_O,
    output reg ALUSrc1_O,
    output reg ALUSrc2_O,
    output reg ExtOp_O,
    output reg LuOp_O,
    output reg load_byte_O,
    output reg [4:0] ALUCtrl_O,

    output reg [4:0] ID_EX_Rs_O,
    output reg [4:0] ID_EX_Rt_O,
    output reg [4:0] ID_EX_Rd_O,
    output reg [4:0] ID_EX_Shamt_O,
    output reg [31:0] Rs_data_O,
    output reg [31:0] Rt_data_O,
    output reg [31:0] Extop_imm_O,
    output reg [31:0] Shift_imm_O

);
    always @(posedge clk or posedge reset) begin
        if (reset)
            begin
                PC_4_O<=0;

                PCSrc_O<=0;
                Branch_O<=0;
                RegWrite_O<=0;
                RegDst_O<=0;
                MemRead_O<=0;
                MemWrite_O<=0;
                MemtoReg_O<=0;
                ALUSrc1_O<=0;
                ALUSrc2_O<=0;
                ExtOp_O<=0;
                LuOp_O<=0;
                ALUCtrl_O<=0;
                load_byte_O<=0;
                ID_EX_Rs_O<=0;
                ID_EX_Rt_O<=0;
                ID_EX_Rd_O<=0;
                ID_EX_Shamt_O<=0;
                Rs_data_O<=0;
                Rt_data_O<=0;
                Extop_imm_O<=0;
                Shift_imm_O<=0;
            end
           else if(flush_Branch)
                       begin
                PC_4_O<=0;

                PCSrc_O<=0;
                Branch_O<=0;
                RegWrite_O<=0;
                RegDst_O<=0;
                MemRead_O<=0;
                MemWrite_O<=0;
                MemtoReg_O<=0;
                ALUSrc1_O<=0;
                ALUSrc2_O<=0;
                ExtOp_O<=0;
                LuOp_O<=0;
                ALUCtrl_O<=0;
                load_byte_O<=0;
                ID_EX_Rs_O<=0;
                ID_EX_Rt_O<=0;
                ID_EX_Rd_O<=0;
                ID_EX_Shamt_O<=0;
                Rs_data_O<=0;
                Rt_data_O<=0;
                Extop_imm_O<=0;
                Shift_imm_O<=0;
            end
        else if (stall[2])
            begin
                PC_4_O<=PC_4_O;

                PCSrc_O<=PCSrc_O;
                Branch_O<=Branch_O;
                RegWrite_O<=RegWrite_O;
                RegDst_O<=RegDst_O;
                MemRead_O<=MemRead_O;
                MemWrite_O<=MemWrite_O;
                MemtoReg_O<=MemtoReg_O;
                ALUSrc1_O<=ALUSrc1_O;
                ALUSrc2_O<=ALUSrc2_O;
                ExtOp_O<=ExtOp_O;
                LuOp_O<=LuOp_O;
                ALUCtrl_O<=ALUCtrl_O;
                load_byte_O<=load_byte_O;
                ID_EX_Rs_O<=ID_EX_Rs_O;
                ID_EX_Rt_O<=ID_EX_Rt_O;
                ID_EX_Rd_O<=ID_EX_Rd_O;
                ID_EX_Shamt_O<=ID_EX_Shamt_O;
                Rs_data_O<=Rs_data_O;
                Rt_data_O<=Rt_data_O;
                Extop_imm_O<=Extop_imm_O;
                Shift_imm_O<=Shift_imm_O;
            end
        else if (!stall[2]&&stall[1])
            begin
                PCSrc_O<=0;
                Branch_O<=0;
                RegWrite_O<=0;
                MemRead_O<=0;
                MemWrite_O<=0;
            end
        else
            begin
                PC_4_O<=PC_4_I;

                PCSrc_O<=PCSrc_I;
                Branch_O<=Branch_I;
                RegWrite_O<=RegWrite_I;
                RegDst_O<=RegDst_I;
                MemRead_O<=MemRead_I;
                MemWrite_O<=MemWrite_I;
                MemtoReg_O<=MemtoReg_I;
                ALUSrc1_O<=ALUSrc1_I;
                ALUSrc2_O<=ALUSrc2_I;
                ExtOp_O<=ExtOp_I;
                LuOp_O<=LuOp_I;
                ALUCtrl_O<=ALUCtrl_I;
                load_byte_O<=load_byte_I;
                ID_EX_Rs_O<=ID_EX_Rs_I;
                ID_EX_Rt_O<=ID_EX_Rt_I;
                ID_EX_Rd_O<=ID_EX_Rd_I;
                ID_EX_Shamt_O<=ID_EX_Shamt_I;
                Rs_data_O<=Rs_data_I;
                Rt_data_O<=Rt_data_I;
                Extop_imm_O<=Extop_imm_I;
                Shift_imm_O<=Shift_imm_I;
            end
    end
endmodule

module EX_MEM (
    input clk,
    input reset,
    input [31:0] ALU_O_I,
    input MemRead_I,
    input MemWrite_I,
    input [1:0] MemtoReg_I,
    input RegWrite_I,
    input [1:0] RegDst_I,
    input [4:0] EX_MEM_rd_I,
    input [4:0] EX_MEM_rt_I,
    input [31:0] Rt_data_I,
    input [31:0] PC_4_I,
    input load_byte_I,
    input [4:0] stall,

    output reg [31:0] Rt_data_O,
    output reg [31:0] ALU_O_O,
    output reg MemRead_O,
    output reg MemWrite_O,
    output reg [1:0] MemtoReg_O,
    output reg load_byte_O,
    output reg RegWrite_O,
    output reg [1:0] RegDst_O,
    output reg [4:0] EX_MEM_rd_O,
    output reg [4:0] EX_MEM_rt_O,
    output reg [31:0] PC_4_O
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            begin
                Rt_data_O<=0;
                ALU_O_O<=0;
                MemRead_O<=0;
                MemWrite_O<=0;
                MemtoReg_O<=0;
                RegWrite_O<=0;
                RegDst_O<=0;
                EX_MEM_rd_O<=0;
                EX_MEM_rt_O<=0;
                PC_4_O<=0;
                load_byte_O<=0;
            end
        else if (stall[3])
            begin
                Rt_data_O<=Rt_data_O;
                ALU_O_O<=ALU_O_O;
                MemRead_O<=MemRead_O;
                MemWrite_O<=MemWrite_O;
                MemtoReg_O<=MemtoReg_O;
                RegWrite_O<=RegWrite_O;
                RegDst_O<=RegDst_O;
                EX_MEM_rd_O<=EX_MEM_rd_O;
                EX_MEM_rt_O<=EX_MEM_rt_O;
                PC_4_O<=PC_4_O;
                load_byte_O<=load_byte_O;
            end
        else if (!stall[3]&&stall[2])
            begin
                MemWrite_O<=0;
                RegWrite_O<=0;
                MemRead_O<=0;
            end
        else
            begin
                Rt_data_O<=Rt_data_I;
                ALU_O_O<=ALU_O_I;
                MemRead_O<=MemRead_I;
                MemWrite_O<=MemWrite_I;
                MemtoReg_O<=MemtoReg_I;
                RegWrite_O<=RegWrite_I;
                RegDst_O<=RegDst_I;
                EX_MEM_rd_O<=EX_MEM_rd_I;
                EX_MEM_rt_O<=EX_MEM_rt_I;
                PC_4_O<=PC_4_I;
                load_byte_O<=load_byte_I;
            end
    end
endmodule

module MEM_WB (
    input clk,
    input reset,

    input [31:0] ALU_O_I,
    input [31:0] MEM_WB_rt_data_I,
    input [1:0] MemtoReg_I,
    input RegWrite_I,
    input [1:0] RegDst_I,
    input [4:0] MEM_WB_Rt_I,
    input [4:0] MEM_WB_Rd_I,
    input MEM_WB_MemRd_I,
    input [31:0] PC_4_I,

    input [4:0] stall,

    output reg [31:0] ALU_O_O,
    output reg [31:0] MEM_WB_rt_data_O,
    output reg [1:0] MemtoReg_O,
    output reg RegWrite_O,
    output reg [1:0] RegDst_O,
    output reg [4:0] MEM_WB_Rt_O,
    output reg [4:0] MEM_WB_Rd_O,
    output reg MEM_WB_MemRd_O,
    output reg [31:0] PC_4_O
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            begin
                ALU_O_O<=0;
                MEM_WB_rt_data_O<=0;
                MemtoReg_O<=0;
                RegWrite_O<=0;
                RegDst_O<=0;
                MEM_WB_Rt_O<=0;
                MEM_WB_Rd_O<=0;
                MEM_WB_MemRd_O<=0;
                PC_4_O<=0;
            end
        else if (stall[4])
            begin
                ALU_O_O<=ALU_O_O;
                MEM_WB_rt_data_O<=MEM_WB_rt_data_O;
                MemtoReg_O<=MemtoReg_O;
                RegWrite_O<=RegWrite_O;
                RegDst_O<=RegDst_O;
                MEM_WB_Rt_O<=MEM_WB_Rt_O;
                MEM_WB_Rd_O<=MEM_WB_Rd_O;
                MEM_WB_MemRd_O<=MEM_WB_MemRd_O;
                PC_4_O<=PC_4_O;
            end
        else if (!stall[4]&&stall[3])
            begin
                RegWrite_O<=0;
                MEM_WB_MemRd_O<=0;
            end
        else
            begin
                ALU_O_O<=ALU_O_I;
                MEM_WB_rt_data_O<=MEM_WB_rt_data_I;
                MemtoReg_O<=MemtoReg_I;
                RegWrite_O<=RegWrite_I;
                RegDst_O<=RegDst_I;
                MEM_WB_Rt_O<=MEM_WB_Rt_I;
                MEM_WB_Rd_O<=MEM_WB_Rd_I;
                MEM_WB_MemRd_O<=MEM_WB_MemRd_I;
                PC_4_O<=PC_4_I;
            end
    end
endmodule
