`timescale 1ns/1ps

module synchronizer_tb;

    parameter PTR_WIDTH = 5;

    logic wr_clk;
    logic rd_clk;
    logic reset;

    logic [PTR_WIDTH-1:0] wr_ptr_gray;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;


    // --------------------------------------------------
    // WRITE CLOCK
    // 10 ns period
    // --------------------------------------------------

    always #5 wr_clk = ~wr_clk;


    // --------------------------------------------------
    // READ CLOCK
    // 14 ns period
    // --------------------------------------------------

    always #7 rd_clk = ~rd_clk;


    // --------------------------------------------------
    // Write-to-Read Synchronizer
    // --------------------------------------------------

    sync_w2r #(
        .PTR_WIDTH(PTR_WIDTH)
    ) u_sync_w2r (
        .rd_clk(rd_clk),
        .reset(reset),
        .wr_ptr_gray(wr_ptr_gray),
        .wr_ptr_gray_sync(wr_ptr_gray_sync)
    );


    // --------------------------------------------------
    // Read-to-Write Synchronizer
    // --------------------------------------------------

    sync_r2w #(
        .PTR_WIDTH(PTR_WIDTH)
    ) u_sync_r2w (
        .wr_clk(wr_clk),
        .reset(reset),
        .rd_ptr_gray(rd_ptr_gray),
        .rd_ptr_gray_sync(rd_ptr_gray_sync)
    );


    // --------------------------------------------------
    // Test sequence
    // --------------------------------------------------

    initial begin

        $dumpfile("sim/synchronizer.vcd");
        $dumpvars(0, synchronizer_tb);

        wr_clk = 0;
        rd_clk = 0;

        reset = 1;

        wr_ptr_gray = '0;
        rd_ptr_gray = '0;

        #20;

        reset = 0;


        // ----------------------------------------------
        // Change write pointer
        // ----------------------------------------------

        #10;
        wr_ptr_gray = 5'b00001;

        #20;
        wr_ptr_gray = 5'b00011;

        #20;
        wr_ptr_gray = 5'b00010;

        #20;
        wr_ptr_gray = 5'b00110;


        // ----------------------------------------------
        // Change read pointer
        // ----------------------------------------------

        #10;
        rd_ptr_gray = 5'b00001;

        #20;
        rd_ptr_gray = 5'b00011;

        #20;
        rd_ptr_gray = 5'b00010;

        #20;
        rd_ptr_gray = 5'b00110;


        #50;

        $finish;

    end


    // --------------------------------------------------
    // Monitor
    // --------------------------------------------------

    always @(posedge wr_clk) begin

        #1;

        $display(
            "T=%0t | WR_CLK | RD_GRAY=%05b | RD_SYNC=%05b",
            $time,
            rd_ptr_gray,
            rd_ptr_gray_sync
        );

    end


    always @(posedge rd_clk) begin

        #1;

        $display(
            "T=%0t | RD_CLK | WR_GRAY=%05b | WR_SYNC=%05b",
            $time,
            wr_ptr_gray,
            wr_ptr_gray_sync
        );

    end

endmodule
