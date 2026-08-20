`timescale 1ns/1ps

module fifo_memory_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = 16;

    logic wr_clk;
    logic rd_clk;

    logic wr_en;
    logic rd_en;

    logic [ADDR_WIDTH-1:0] wr_addr;
    logic [ADDR_WIDTH-1:0] rd_addr;

    logic [DATA_WIDTH-1:0] wr_data;
    logic [DATA_WIDTH-1:0] rd_data;


    // --------------------------------------------------
    // Write clock
    // 10 ns period
    // --------------------------------------------------

    always #5 wr_clk = ~wr_clk;


    // --------------------------------------------------
    // Read clock
    // 14 ns period
    // --------------------------------------------------

    always #7 rd_clk = ~rd_clk;


    // --------------------------------------------------
    // DUT
    // --------------------------------------------------

    fifo_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (

        .wr_clk(wr_clk),
        .rd_clk(rd_clk),

        .wr_en(wr_en),
        .rd_en(rd_en),

        .wr_addr(wr_addr),
        .rd_addr(rd_addr),

        .wr_data(wr_data),
        .rd_data(rd_data)

    );


    // --------------------------------------------------
    // Test
    // --------------------------------------------------

    initial begin

        $dumpfile("sim/fifo_memory.vcd");
        $dumpvars(0, fifo_memory_tb);

        wr_clk  = 0;
        rd_clk  = 0;

        wr_en   = 0;
        rd_en   = 0;

        wr_addr = 0;
        rd_addr = 0;

        wr_data = 0;


        // ----------------------------------------------
        // WRITE DATA
        // ----------------------------------------------

        #10;

        $display("");
        $display("========================================");
        $display("WRITE TEST");
        $display("========================================");

        wr_en   = 1;
        wr_addr = 4'd0;
        wr_data = 8'hA5;

        #10;

        wr_addr = 4'd1;
        wr_data = 8'h3C;

        #10;

        wr_addr = 4'd2;
        wr_data = 8'hF0;

        #10;

        wr_en = 0;


        // ----------------------------------------------
        // READ DATA
        // ----------------------------------------------

        #10;

        $display("");
        $display("========================================");
        $display("READ TEST");
        $display("========================================");

        rd_en   = 1;
        rd_addr = 4'd0;

        #14;

        $display(
            "Address=%0d | Read Data=%02h",
            rd_addr,
            rd_data
        );

        rd_addr = 4'd1;

        #14;

        $display(
            "Address=%0d | Read Data=%02h",
            rd_addr,
            rd_data
        );

        rd_addr = 4'd2;

        #14;

        $display(
            "Address=%0d | Read Data=%02h",
            rd_addr,
            rd_data
        );

        rd_en = 0;


        #20;

        $finish;

    end

endmodule
