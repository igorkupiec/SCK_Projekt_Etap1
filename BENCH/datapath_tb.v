`timescale 1ns / 1ps

module testbench;

    localparam K = 16;
    localparam M = 8;
    localparam CLK_PERIOD = 10;

    reg                  i_clk;
    reg                  i_rstn;
    reg  [K-1:0]         i_ddata;
    reg  [$clog2(M)-1:0] i_rd;
    reg  [$clog2(M)-1:0] i_rs;
    reg  [$clog2(M)-1:0] i_rt;
    reg  [3:0]           i_oper;
    reg  [K-1:0]         i_imm;
    reg  [1:0]           i_isel;

    wire signed [K-1:0]  o_result;
    wire [5:0]           o_flag;

    datapath dut (
        .i_clk    (i_clk),
        .i_rstn   (i_rstn),
        .i_ddata  (i_ddata),
        .i_rd     (i_rd),
        .i_rs     (i_rs),
        .i_rt     (i_rt),
        .i_oper   (i_oper),
        .i_imm    (i_imm),
        .i_isel   (i_isel),
        .o_result (o_result),
        .o_flag   (o_flag)
    );

    initial i_clk = 0;
    always #(CLK_PERIOD/2) i_clk = ~i_clk;

    initial begin
        $dumpfile("datapath_tb.vcd");
        $dumpvars(0, testbench);

        // --- TEST 1: Reset asynchroniczny ---
        i_rstn = 0; i_ddata = 0; i_rd = 0; i_rs = 0; i_rt = 0; i_oper = 0; i_imm = 0; i_isel = 0;
        #(CLK_PERIOD * 2);
        $display("Test 1  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        @(negedge i_clk);
        i_rstn = 1;

        // --- TEST 2: Blokada zapisu/odczytu R0 ---
        @(negedge i_clk);
        i_rd = 3'd0; i_ddata = 16'h1234; i_rs = 3'd0; i_rt = 3'd0; i_isel = 2'd0; i_oper = 4'd0;
        @(posedge i_clk); @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 2  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 3: Zapis do R1 (10) i odczyt przez port sdata (10 + 5 = 15) ---
        @(negedge i_clk);
        i_rd = 3'd1; i_ddata = 16'h000A;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd1; i_imm = 16'h0005; i_isel = 2'd2; i_oper = 4'd0;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 3  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 4: Zapis do R2 (20) i odczyt przez port tdata (30 - 20 = 10) ---
        @(negedge i_clk);
        i_rd = 3'd2; i_ddata = 16'h0014;
        @(negedge i_clk);
        i_rd = 3'd0; i_rt = 3'd2; i_imm = 16'h001E; i_isel = 2'd3; i_oper = 4'd1;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 4  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 5: Odwrocenie argumentow i_isel = 1 (R2 - R1 = 20 - 10 = 10) ---
        @(negedge i_clk);
        i_rs = 3'd1; i_rt = 3'd2; i_isel = 2'd1; i_oper = 4'd1;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 5  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 6: Przepelnienie U2 - flaga O (32767 + 1 = -32768) ---
        @(negedge i_clk);
        i_rd = 3'd3; i_ddata = 16'h7FFF;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd3; i_imm = 16'h0001; i_isel = 2'd2; i_oper = 4'd0;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 6  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 7: Przeniesienie - flaga C oraz Z (0xFFFF + 1 = 0) ---
        @(negedge i_clk);
        i_rd = 3'd4; i_ddata = 16'hFFFF;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd4; i_imm = 16'h0001; i_isel = 2'd2; i_oper = 4'd0;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 7  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 8: Operacja AND + kod termometrowy - flaga T ---
        @(negedge i_clk);
        i_rs = 3'd4; i_imm = 16'h00FF; i_isel = 2'd2; i_oper = 4'd2;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 8  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 9: Operacja OR (0x5555 | 0xAAAA = 0xFFFF, flaga N) ---
        @(negedge i_clk);
        i_rd = 3'd5; i_ddata = 16'h5555;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd5; i_imm = 16'hAAAA; i_isel = 2'd2; i_oper = 4'd3;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 9  | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 10: Przesuniecie logiczne w prawo (0x7FFF >> 4 = 0x07FF) ---
        @(negedge i_clk);
        i_rs = 3'd3; i_imm = 16'hFFFC; i_isel = 2'd2; i_oper = 4'd5;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 10 | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 11: Przesuniecie arytmetyczne w prawo (0x8000 >>> 4 = 0xF800) ---
        @(negedge i_clk);
        i_rd = 3'd6; i_ddata = 16'h8000;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd6; i_imm = 16'hFFFC; i_isel = 2'd2; i_oper = 4'd6;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 11 | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 12: Zliczanie jedynek od prawej CTO (0xFFFF0007 -> 3) ---
        @(negedge i_clk);
        i_rd = 3'd7; i_ddata = 16'h0007;
        @(negedge i_clk);
        i_rd = 3'd0; i_rs = 3'd7; i_rt = 3'd4; i_isel = 2'd0; i_oper = 4'd7;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 12 | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 13: Dekoder Zero-Hot poprawny (0xFFFEFFFF -> indeks 16, E=0) ---
        @(negedge i_clk);
        i_rs = 3'd4; i_imm = 16'hFFFE; i_isel = 2'd2; i_oper = 4'd8;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 13 | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        // --- TEST 14: Dekoder Zero-Hot blad (E=1) ---
        @(negedge i_clk);
        i_rs = 3'd1; i_rt = 3'd2; i_isel = 2'd0; i_oper = 4'd8;
        @(posedge i_clk); @(posedge i_clk); #1;
        $display("Test 14 | Czas: %0t ns | res: %h | flag: %b", $time, o_result, o_flag);

        #(CLK_PERIOD * 2);
        $finish;
    end

endmodule