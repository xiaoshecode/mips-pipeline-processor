// Transcribed from the original design report, pp. 15–16.

module Forwarding (
    input [31:0] EX_MEM_alu_res,
    input [31:0] MEM_WB_wb_res,
    input [31:0] MEM_WB_ALU_out,

    input [4:0] IF_ID_rs,
    input [4:0] IF_ID_rt,

    input ID_EX_MemRead,
    input [4:0] ID_EX_rs,
    input [4:0] ID_EX_rt,
    input [4:0] ID_EX_rd,//consider
    input [31:0] ID_EX_rs_data,
    input [31:0] ID_EX_rt_data,

    input [1:0] EX_MEM_RegDst,
    input [4:0] EX_MEM_rd,
    input [4:0] EX_MEM_rt,
    input [31:0] EX_MEM_Rt_data,
    input EX_MEM_MemWrite,
    input EX_MEM_RegWr,

    input [1:0] MEM_WB_RegDst,
    input [4:0] MEM_WB_rt,
    input [4:0] MEM_WB_rd,
    input MEM_WB_MemRd,
    input MEM_WB_RegWr,

    output [31:0] Ex_rs_data,
    output [31:0] Ex_rt_data,
    output [31:0] MEM_Write_op,
    output wire [4:0]  stall
);
//RAW 数据冒险
wire [4:0] EX_Write_register,MEM_Writer_register;
assign EX_Write_register=(EX_MEM_RegDst==2'b00)?EX_MEM_rt:
                      (EX_MEM_RegDst==2'b01)?8'd31:
                      (EX_MEM_RegDst==2'b11)?EX_MEM_rd:0;
assign MEM_Writer_register=(MEM_WB_RegDst==2'b00)?MEM_WB_rt:
                            (MEM_WB_RegDst==2'b01)?8'd31:
                            (MEM_WB_RegDst==2'b11)?MEM_WB_rd:0;
//rs 相关转发
    assign Ex_rs_data=(ID_EX_rs!=0 && EX_MEM_RegWr && EX_Write_register==
ID_EX_rs)?EX_MEM_alu_res:
                        (ID_EX_rs!=0 && MEM_WB_RegWr && MEM_WB_MemRd &&
MEM_Writer_register== ID_EX_rs)?MEM_WB_wb_res:
                        (ID_EX_rs!=0 && MEM_WB_RegWr && MEM_Writer_register==
ID_EX_rs)?MEM_WB_ALU_out:
                        ID_EX_rs_data;
//rt 相关转发,一定为         R 指令
    assign Ex_rt_data=(ID_EX_rt!=0 && EX_MEM_RegWr && EX_Write_register==
ID_EX_rt)?EX_MEM_alu_res:
                      (ID_EX_rt!=0 &&  MEM_WB_RegWr &&   MEM_WB_MemRd    &&
MEM_Writer_register==ID_EX_rt)?MEM_WB_wb_res:
                      (ID_EX_rt!=0 &&  MEM_WB_RegWr
&&   MEM_Writer_register==ID_EX_rt)?MEM_WB_ALU_out:
                        ID_EX_rt_data;
//MEM_WB
    assign MEM_Write_op=(EX_MEM_MemWrite && MEM_WB_MemRd &&
EX_MEM_rt==MEM_WB_rt)?MEM_WB_wb_res:
                        EX_MEM_Rt_data;
//解决   load-use  冒险
    assign stall=(ID_EX_MemRead &&
(IF_ID_rs==ID_EX_rt||IF_ID_rt==ID_EX_rt))?5'b11000:
            5'b00000;

//控制冒险,j,beq
//Flush
endmodule

module Flush (
    input [1:0] PCSrc,
    input ID_EX_Branch,
    input EX_zero,
    output flush_Branch,
    output flush_IF_ID
);
//JUMP
    assign flush_IF_ID=(PCSrc!=2'b00)?1'b1:1'b0;
//EX 阶段提前判断分支，并进行跳转
    assign flush_Branch=(ID_EX_Branch && EX_zero)?1'b1:1'b0;
endmodule
