`timescale 1ns/1ps

module cdc_latency_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter PTR_WIDTH  = ADDR_WIDTH + 1;
    parameter FIFO_DEPTH = 16;


    // ==================================================
    // CLOCKS
    // ==================================================

    logic wr_clk;
    logic rd_clk;

    always #5 wr_clk = ~wr_clk;
    always #7 rd_clk = ~rd_clk;


    // ==================================================
    // RESET
    // ==================================================

    logic wr_reset;
    logic rd_reset;


    // ==================================================
    // WRITE INTERFACE
    // ==================================================

    logic                  wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic                  full;


    // ==================================================
    // READ INTERFACE
    // ==================================================

    logic                  rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic                  empty;


    // ==================================================
    // DUT
    // ==================================================

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (

        .wr_clk(wr_clk),
        .wr_reset(wr_reset),

        .wr_en(wr_en),
        .wr_data(wr_data),
        .full(full),

        .rd_clk(rd_clk),
        .rd_reset(rd_reset),

        .rd_en(rd_en),
        .rd_data(rd_data),

        .empty(empty)
    );


    // ==================================================
    // MONITOR WRITE POINTER -> READ DOMAIN
    // ==================================================

    always @(posedge rd_clk) begin

        #1;

        $display(
            "RD_CLK | time=%0t | WR_GRAY=%05b | FF1=%05b | FF2=%05b | SYNC=%05b | EMPTY=%b",
            $time,
            dut.wr_ptr_gray,
            dut.wr_sync_ff1,
            dut.wr_sync_ff2,
            dut.wr_ptr_gray_sync,
            empty
        );

    end


    // ==================================================
    // MONITOR READ POINTER -> WRITE DOMAIN
    // ==================================================

    always @(posedge wr_clk) begin

        #1;

        $display(
            "WR_CLK | time=%0t | RD_GRAY=%05b | FF1=%05b | FF2=%05b | SYNC=%05b | FULL=%b",
            $time,
            dut.rd_ptr_gray,
            dut.rd_sync_ff1,
            dut.rd_sync_ff2,
            dut.rd_ptr_gray_sync,
            full
        );

    end


    // ==================================================
    // TEST
    // ==================================================

    initial begin

        $dumpfile("sim/cdc_latency.vcd");
        $dumpvars(0, cdc_latency_tb);


        wr_clk   = 0;
        rd_clk   = 0;

        wr_reset = 1;
        rd_reset = 1;

        wr_en    = 0;
        rd_en    = 0;

        wr_data  = 0;


        // ==================================================
        // RESET
        // ==================================================

        #30;

        wr_reset = 0;
        rd_reset = 0;

        $display("");
        $display("==============================================");
        $display("       CDC SYNCHRONIZER LATENCY TEST");
        $display("==============================================");
        $display("Write Clock = 10 ns");
        $display("Read Clock  = 14 ns");
        $display("==============================================");


        // ==================================================
        // WRITE FIRST DATA
        // ==================================================

        @(negedge wr_clk);

        wr_en   = 1;
        wr_data = 8'hA5;

        $display("");
        $display("WRITE EVENT: DATA=A5");

        @(negedge wr_clk);

        wr_en = 0;


        // ==================================================
        // WAIT
        // ==================================================

        #100;


        // ==================================================
        // WRITE SECOND DATA
        // ==================================================

        @(negedge wr_clk);

        wr_en   = 1;
        wr_data = 8'h5A;

        $display("");
        $display("WRITE EVENT: DATA=5A");

        @(negedge wr_clk);

        wr_en = 0;


        // ==================================================
        // WAIT
        // ==================================================

        #100;


        // ==================================================
        // READ FIRST DATA
        // ==================================================

        @(negedge rd_clk);

        rd_en = 1;

        $display("");
        $display("READ EVENT ENABLED");


        repeat (3)
            @(posedge rd_clk);

        rd_en = 0;


        // ==================================================
        // FINISH
        // ==================================================

        #50;

        $display("");
        $display("==============================================");
        $display("CDC LATENCY TEST COMPLETE");
        $display("==============================================");

        $finish;

    end

endmodule
