`timescale 1ns/1ps
module mips_core (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] instruction_address,
    input  wire [31:0] instruction_data,
    output wire        data_read,
    output wire        data_write,
    output wire [31:0] data_address,
    output wire [31:0] data_write_data,
    input  wire [31:0] data_read_data
);
    localparam [3:0] ALU_ADD = 0, ALU_SUB = 1, ALU_AND = 2, ALU_OR = 3,
                     ALU_XOR = 4, ALU_NOR = 5, ALU_SLT = 6, ALU_SLTU = 7,
                     ALU_SLL = 8, ALU_SRL = 9, ALU_SRA = 10, ALU_LUI = 11;

    reg [31:0] registers [0:31];
    reg [31:0] pc;
    assign instruction_address = pc;

    reg        if_valid;
    reg [31:0] if_pc_plus4;
    reg [31:0] if_instruction;

    reg        ex_valid, ex_use_imm, ex_reg_write, ex_load, ex_load_byte, ex_store;
    reg        ex_beq, ex_bne, ex_jump, ex_jump_reg, ex_link;
    reg [3:0]  ex_alu;
    reg [4:0]  ex_rs, ex_rt, ex_dest, ex_shift;
    reg [31:0] ex_pc_plus4, ex_left_value, ex_right_value, ex_imm;
    reg [25:0] ex_jump_bits;

    reg        mem_valid, mem_reg_write, mem_load, mem_load_byte, mem_store;
    reg [4:0]  mem_dest;
    reg [31:0] mem_result, mem_store_value;

    reg        wb_valid, wb_reg_write;
    reg [4:0]  wb_dest;
    reg [31:0] wb_value;

    wire [5:0] opcode = if_instruction[31:26];
    wire [5:0] function_code = if_instruction[5:0];
    wire [4:0] rs = if_instruction[25:21];
    wire [4:0] rt = if_instruction[20:16];
    wire [4:0] rd = if_instruction[15:11];
    wire [31:0] immediate_signed = {{16{if_instruction[15]}}, if_instruction[15:0]};
    wire [31:0] immediate_unsigned = {16'b0, if_instruction[15:0]};
    wire wb_active = wb_valid && wb_reg_write && wb_dest != 0;

    reg id_uses_rs, id_uses_rt, id_use_imm, id_zero_extend, id_reg_write;
    reg id_load, id_load_byte, id_store, id_beq, id_bne, id_jump, id_jump_reg, id_link;
    reg [3:0] id_alu;
    reg [4:0] id_dest;

    always @* begin
        id_uses_rs = 0;
        id_uses_rt = 0;
        id_use_imm = 0;
        id_zero_extend = 0;
        id_reg_write = 0;
        id_load = 0;
        id_load_byte = 0;
        id_store = 0;
        id_beq = 0;
        id_bne = 0;
        id_jump = 0;
        id_jump_reg = 0;
        id_link = 0;
        id_alu = ALU_ADD;
        id_dest = rt;
        case (opcode)
            6'h00: begin
                id_dest = rd;
                id_reg_write = 1;
                id_uses_rs = 1;
                id_uses_rt = 1;
                case (function_code)
                    6'h20, 6'h21: id_alu = ALU_ADD;
                    6'h22, 6'h23: id_alu = ALU_SUB;
                    6'h24: id_alu = ALU_AND;
                    6'h25: id_alu = ALU_OR;
                    6'h26: id_alu = ALU_XOR;
                    6'h27: id_alu = ALU_NOR;
                    6'h2a: id_alu = ALU_SLT;
                    6'h2b: id_alu = ALU_SLTU;
                    6'h00, 6'h02, 6'h03: begin
                        id_uses_rs = 0;
                        case (function_code)
                            6'h00: id_alu = ALU_SLL;
                            6'h02: id_alu = ALU_SRL;
                            default: id_alu = ALU_SRA;
                        endcase
                    end
                    6'h08: begin
                        id_jump_reg = 1;
                        id_reg_write = 0;
                        id_uses_rt = 0;
                    end
                    default: begin
                        id_reg_write = 0;
                        id_uses_rs = 0;
                        id_uses_rt = 0;
                    end
                endcase
            end
            6'h08, 6'h09, 6'h0a, 6'h0c, 6'h0d, 6'h0e, 6'h0f: begin
                id_uses_rs = opcode != 6'h0f;
                id_use_imm = 1;
                id_reg_write = 1;
                case (opcode)
                    6'h0a: id_alu = ALU_SLT;
                    6'h0c: begin id_alu = ALU_AND; id_zero_extend = 1; end
                    6'h0d: begin id_alu = ALU_OR;  id_zero_extend = 1; end
                    6'h0e: begin id_alu = ALU_XOR; id_zero_extend = 1; end
                    6'h0f: id_alu = ALU_LUI;
                    default: id_alu = ALU_ADD;
                endcase
            end
            6'h20, 6'h23, 6'h2b: begin
                id_uses_rs = 1;
                id_uses_rt = opcode == 6'h2b;
                id_use_imm = 1;
                id_load = opcode != 6'h2b;
                id_load_byte = opcode == 6'h20;
                id_store = opcode == 6'h2b;
                id_reg_write = id_load;
            end
            6'h04, 6'h05: begin
                id_uses_rs = 1;
                id_uses_rt = 1;
                id_beq = opcode == 6'h04;
                id_bne = opcode == 6'h05;
            end
            6'h02, 6'h03: begin
                id_jump = 1;
                id_link = opcode == 6'h03;
                id_reg_write = id_link;
                id_dest = 31;
            end
            default: begin end
        endcase
    end

    wire load_use_stall = if_valid && ex_valid && ex_load && ex_dest != 0
        && ((id_uses_rs && rs == ex_dest) || (id_uses_rt && rt == ex_dest));
    wire [31:0] id_left = rs == 0 ? 32'b0 : (wb_active && wb_dest == rs ? wb_value : registers[rs]);
    wire [31:0] id_right = rt == 0 ? 32'b0 : (wb_active && wb_dest == rt ? wb_value : registers[rt]);

    wire mem_forward = mem_valid && mem_reg_write && !mem_load && mem_dest != 0;
    wire [31:0] ex_left = mem_forward && mem_dest == ex_rs ? mem_result :
                          wb_active && wb_dest == ex_rs ? wb_value : ex_left_value;
    wire [31:0] ex_right = mem_forward && mem_dest == ex_rt ? mem_result :
                           wb_active && wb_dest == ex_rt ? wb_value : ex_right_value;
    wire [31:0] alu_right = ex_use_imm ? ex_imm : ex_right;

    reg [31:0] alu_result;
    always @* begin
        case (ex_alu)
            ALU_SUB:  alu_result = ex_left - alu_right;
            ALU_AND:  alu_result = ex_left & alu_right;
            ALU_OR:   alu_result = ex_left | alu_right;
            ALU_XOR:  alu_result = ex_left ^ alu_right;
            ALU_NOR:  alu_result = ~(ex_left | alu_right);
            ALU_SLT:  alu_result = {31'b0, $signed(ex_left) < $signed(alu_right)};
            ALU_SLTU: alu_result = {31'b0, ex_left < alu_right};
            ALU_SLL:  alu_result = ex_right << ex_shift;
            ALU_SRL:  alu_result = ex_right >> ex_shift;
            ALU_SRA:  alu_result = $signed(ex_right) >>> ex_shift;
            ALU_LUI:  alu_result = {ex_imm[15:0], 16'b0};
            default:  alu_result = ex_left + alu_right;
        endcase
    end

    wire branch_taken = (ex_beq && ex_left == ex_right) || (ex_bne && ex_left != ex_right);
    wire redirect = ex_valid && (branch_taken || ex_jump || ex_jump_reg);
    wire [31:0] redirect_address = ex_jump_reg ? ex_left :
        ex_jump ? {ex_pc_plus4[31:28], ex_jump_bits, 2'b00} :
        ex_pc_plus4 + (ex_imm << 2);

    assign data_read = mem_valid && mem_load;
    assign data_write = mem_valid && mem_store;
    assign data_address = mem_result;
    assign data_write_data = mem_store_value;
    reg [7:0] selected_byte;
    always @* begin
        case (mem_result[1:0])
            2'd0: selected_byte = data_read_data[7:0];
            2'd1: selected_byte = data_read_data[15:8];
            2'd2: selected_byte = data_read_data[23:16];
            2'd3: selected_byte = data_read_data[31:24];
        endcase
    end

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            pc <= 0;
            if_valid <= 0;
            ex_valid <= 0;
            mem_valid <= 0;
            wb_valid <= 0;
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 0;
        end else begin
            if (wb_active)
                registers[wb_dest] <= wb_value;

            // Older instructions advance even when IF and ID must stall.
            wb_valid <= mem_valid;
            wb_reg_write <= mem_reg_write;
            wb_dest <= mem_dest;
            wb_value <= mem_load ? (mem_load_byte ? {{24{selected_byte[7]}}, selected_byte} : data_read_data)
                                 : mem_result;
            mem_valid <= ex_valid;
            mem_reg_write <= ex_reg_write;
            mem_load <= ex_load;
            mem_load_byte <= ex_load_byte;
            mem_store <= ex_store;
            mem_dest <= ex_dest;
            mem_result <= ex_link ? ex_pc_plus4 : alu_result;
            mem_store_value <= ex_right;

            if (redirect) begin
                pc <= redirect_address;
                if_valid <= 0;
                ex_valid <= 0;
            end else if (load_use_stall) begin
                ex_valid <= 0;
            end else begin
                ex_valid <= if_valid;
                ex_use_imm <= id_use_imm;
                ex_reg_write <= id_reg_write;
                ex_load <= id_load;
                ex_load_byte <= id_load_byte;
                ex_store <= id_store;
                ex_beq <= id_beq;
                ex_bne <= id_bne;
                ex_jump <= id_jump;
                ex_jump_reg <= id_jump_reg;
                ex_link <= id_link;
                ex_alu <= id_alu;
                ex_rs <= rs;
                ex_rt <= rt;
                ex_dest <= id_dest;
                ex_shift <= if_instruction[10:6];
                ex_pc_plus4 <= if_pc_plus4;
                ex_left_value <= id_left;
                ex_right_value <= id_right;
                ex_imm <= id_zero_extend ? immediate_unsigned : immediate_signed;
                ex_jump_bits <= if_instruction[25:0];

                if_valid <= 1;
                if_pc_plus4 <= pc + 32'd4;
                if_instruction <= instruction_data;
                pc <= pc + 32'd4;
            end
        end
    end
endmodule
