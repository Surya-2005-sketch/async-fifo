`timescale 1ns/1ps

module fifo_status_tb;

    parameter PTR_WIDTH = 5;

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;

    logic wr_en;
    logic rd_en;

    logic full;
    logic empty;

    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;

    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;

    logic full_next;
    logic empty_next;


    fifo_status #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (

        .wr_ptr_bin(wr_ptr_bin),
        .wr_ptr_gray(wr_ptr_gray),

        .rd_ptr_bin(rd_ptr_bin),
        .rd_ptr_gray(rd_ptr_gray),

        .rd_ptr_gray_sync(rd_ptr_gray_sync),
        .wr_ptr_gray_sync(wr_ptr_gray_sync),

        .wr_en(wr_en),
        .rd_en(rd_en),

        .full(full),
        .empty(empty),

        .wr_ptr_bin_next(wr_ptr_bin_next),
        .wr_ptr_gray_next(wr_ptr_gray_next),

        .rd_ptr_bin_next(rd_ptr_bin_next),
        .rd_ptr_gray_next(rd_ptr_gray_next),

        .full_next(full_next),
        .empty_next(empty_next)
    );


    function automatic [PTR_WIDTH-1:0] bin_to_gray(
        input [PTR_WIDTH-1:0] bin
    );
        bin_to_gray = bin ^ (bin >> 1);
    endfunction


    initial begin

        $dumpfile("sim/fifo_status.vcd");
        $dumpvars(0, fifo_status_tb);

        // Initial state
        wr_ptr_bin = 5'b00000;
        rd_ptr_bin = 5'b00000;

        wr_ptr_gray = bin_to_gray(wr_ptr_bin);
        rd_ptr_gray = bin_to_gray(rd_ptr_bin);

        rd_ptr_gray_sync = rd_ptr_gray;
        wr_ptr_gray_sync = wr_ptr_gray;

        wr_en = 0;
        rd_en = 0;

        full  = 0;
        empty = 1;

        #10;

        $display("========================================");
        $display("TEST 1: INITIAL EMPTY");
        $display("========================================");

        $display(
            "WR_BIN=%05b WR_GRAY=%05b | RD_BIN=%05b RD_GRAY=%05b",
            wr_ptr_bin,
            wr_ptr_gray,
            rd_ptr_bin,
            rd_ptr_gray
        );

        $display(
            "EMPTY_NEXT=%b FULL_NEXT=%b",
            empty_next,
            full_next
        );


        // ------------------------------------------------
       // Test 2: One write
      // ------------------------------------------------

       $display("");
       $display("========================================");
       $display("TEST 2: ONE WRITE");
       $display("========================================");

       wr_en = 1;
       full  = 0;

       #10;

       $display(
            "WR_BIN_NEXT=%05b",
             wr_ptr_bin_next
       );

       $display(
            "WR_GRAY_NEXT=%05b",
             wr_ptr_gray_next
       );

       $display(
            "EMPTY_NEXT BEFORE CDC=%b",
             empty_next
       );


       // Simulate the write pointer crossing
       // into the read clock domain.

      wr_ptr_gray_sync = wr_ptr_gray_next;

      #10;

      $display(
          "EMPTY_NEXT AFTER CDC=%b",
           empty_next
      );


        // ------------------------------------------------
        // Test 3: Full condition
        // ------------------------------------------------

        $display("");
        $display("========================================");
        $display("TEST 3: FULL CONDITION");
        $display("========================================");

        wr_en = 1;

        // Read pointer = 00000
        rd_ptr_bin = 5'b00000;
        rd_ptr_gray = bin_to_gray(rd_ptr_bin);
        rd_ptr_gray_sync = rd_ptr_gray;

        // Write pointer = 01111
        wr_ptr_bin = 5'b01111;
        wr_ptr_gray = bin_to_gray(wr_ptr_bin);

        #10;

        $display(
            "WR_BIN=%05b",
            wr_ptr_bin
        );

        $display(
            "WR_GRAY_NEXT=%05b",
            wr_ptr_gray_next
        );

        $display(
            "FULL_NEXT=%b",
            full_next
        );


        // ------------------------------------------------
        // Test 4: Read pointer catches write pointer
        // ------------------------------------------------

        $display("");
        $display("========================================");
        $display("TEST 4: EMPTY CONDITION");
        $display("========================================");

        wr_en = 0;

        rd_ptr_bin = 5'b00100;
        rd_ptr_gray = bin_to_gray(rd_ptr_bin);

        wr_ptr_bin = 5'b00100;
        wr_ptr_gray = bin_to_gray(wr_ptr_bin);

        wr_ptr_gray_sync = wr_ptr_gray;

        #10;

        $display(
            "WR_GRAY=%05b",
            wr_ptr_gray
        );

        $display(
            "RD_GRAY_NEXT=%05b",
            rd_ptr_gray_next
        );

        $display(
            "EMPTY_NEXT=%b",
            empty_next
        );


        #10;

        $finish;

    end

endmodule
