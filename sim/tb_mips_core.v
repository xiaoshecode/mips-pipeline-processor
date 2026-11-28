`timescale 1ns/1ps
module tb_mips_core;
    reg clk = 0;
    reg reset = 1;
    always #5 clk = ~clk;

    wire [31:0] pc, data_address, write_value;
    wire data_read, data_write;
    reg [31:0] imem [0:63];
    reg [31:0] dmem [0:63];
    wire [31:0] instruction = pc < 256 ? imem[pc[7:2]] : 32'b0;
    wire [31:0] read_value = data_address < 256 ? dmem[data_address[7:2]] : 32'b0;

    mips_core dut (
        .clk(clk), .reset(reset), .instruction_address(pc), .instruction_data(instruction),
        .data_read(data_read), .data_write(data_write), .data_address(data_address),
        .data_write_data(write_value), .data_read_data(read_value)
    );

    integer stalls = 0;
    always @(posedge clk) begin
        if (!reset && data_write) begin
            if (data_address >= 256 || data_address[1:0] != 0)
                $fatal(1, "unexpected store address %h", data_address);
            dmem[data_address[7:2]] <= write_value;
        end
        if (!reset && dut.load_use_stall)
            stalls <= stalls + 1;
    end

    function [31:0] i_type;
        input [5:0] op;
        input [4:0] rs, rt;
        input [15:0] imm;
        begin i_type = {op, rs, rt, imm}; end
    endfunction

    function [31:0] r_type;
        input [4:0] rs, rt, rd;
        input [5:0] fn;
        begin r_type = {6'd0, rs, rt, rd, 5'd0, fn}; end
    endfunction

    task check;
        input integer index;
        input [31:0] expected;
        begin
            if (dmem[index] !== expected)
                $fatal(1, "dmem[%0d] expected %h, got %h", index, expected, dmem[index]);
        end
    endtask

    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            imem[i] = 0;
            dmem[i] = 32'hdeadbeef;
        end
        imem[0]  = i_type(6'h08, 0, 1, 5);        // addi r1, r0, 5
        imem[1]  = i_type(6'h08, 1, 1, 4);        // addi r1, r1, 4
        imem[2]  = r_type(1, 1, 2, 6'h20);        // add  r2, r1, r1 (newest forwarding)
        imem[3]  = i_type(6'h2b, 0, 2, 0);        // sw   r2, 0(r0)
        imem[4]  = i_type(6'h23, 0, 3, 0);        // lw   r3, 0(r0)
        imem[5]  = r_type(3, 1, 4, 6'h20);        // add  r4, r3, r1 (load-use stall)
        imem[6]  = i_type(6'h2b, 0, 4, 4);        // sw   r4, 4(r0)
        imem[7]  = i_type(6'h04, 4, 4, 1);        // beq  r4, r4, jump to 9
        imem[8]  = i_type(6'h2b, 0, 0, 4);        // wrong-path store
        imem[9]  = i_type(6'h05, 4, 1, 1);        // bne  r4, r1, jump to 11
        imem[10] = i_type(6'h2b, 0, 0, 4);        // wrong-path store
        imem[11] = i_type(6'h0f, 0, 5, 16'h0080); // lui  r5, 0x0080
        imem[12] = i_type(6'h2b, 0, 5, 8);        // sw   r5, 8(r0)
        imem[13] = i_type(6'h20, 0, 6, 10);       // lb   r6, 10(r0) (sign extension)
        imem[14] = i_type(6'h2b, 0, 6, 12);       // sw   r6, 12(r0) (second stall)
        imem[15] = {6'h02, 26'd18};               // j    18
        imem[16] = i_type(6'h2b, 0, 0, 12);       // wrong-path store
        imem[18] = {6'h03, 26'd24};               // jal  24
        imem[19] = i_type(6'h2b, 0, 31, 16);      // sw   r31, 16(r0)
        imem[20] = i_type(6'h08, 0, 0, 31);       // addi r0, r0, 31 (ignored)
        imem[21] = i_type(6'h2b, 0, 0, 20);       // sw   r0, 20(r0)
        imem[22] = {6'h02, 26'd22};               // stop loop
        imem[24] = i_type(6'h0d, 0, 7, 42);       // ori  r7, r0, 42
        imem[25] = i_type(6'h2b, 0, 7, 24);       // sw   r7, 24(r0)
        imem[26] = r_type(31, 0, 0, 6'h08);       // jr   r31

        repeat (2) @(negedge clk);
        reset = 0;
        repeat (65) @(negedge clk);
        check(0, 18);
        check(1, 27);
        check(2, 32'h00800000);
        check(3, 32'hffffff80);
        check(4, 19 * 4);
        check(5, 0);
        check(6, 42);
        if (stalls != 2)
            $fatal(1, "expected two load-use stalls, got %0d", stalls);
        $display("PASS: forwarding, load-use stalls, branch flushing, byte loads, and jumps");
        $finish;
    end
endmodule
