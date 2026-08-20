`timescale 1ns/1ps

module fifo_full_wrap_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter PTR_WIDTH  = 5;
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
    // EXPECTED DATA
    // ==================================================

    logic [DATA_WIDTH-1:0] expected_data [0:FIFO_DEPTH-1];

    integer i;
    integer errors;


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
    // TEST
    // ==================================================

    initial begin

        $dumpfile("sim/fifo_full_wrap.vcd");
        $dumpvars(0, fifo_full_wrap_tb);


        wr_clk   = 0;
        rd_clk   = 0;

        wr_reset = 1;
        rd_reset = 1;

        wr_en    = 0;
        rd_en    = 0;

        wr_data  = 0;

        errors = 0;


        // ==================================================
        // RESET
        // ==================================================

        #30;

        wr_reset = 0;
        rd_reset = 0;

        $display("");
        $display("========================================");
        $display("ASYNC FIFO FULL / WRAPAROUND TEST");
        $display("========================================");


        // ==================================================
        // TEST 1: WRITE EXACTLY 16 ENTRIES
        // ==================================================

        $display("");
        $display("TEST 1: WRITE 16 ENTRIES");
        $display("----------------------------------------");

        for (i = 0; i < 16; i = i + 1) begin

            @(negedge wr_clk);

            if (!full) begin

                wr_en   = 1;
                wr_data = 8'h10 + i;

                expected_data[i] = wr_data;

                $display(
                    "WRITE %2d | time=%0t | data=%02h",
                    i,
                    $time,
                    wr_data
                );

            end
            else begin

                $display(
                    "ERROR: FIFO became FULL before 16 writes"
                );

                errors = errors + 1;

            end

        end

        @(negedge wr_clk);
        wr_en = 0;


        // ==================================================
        // TEST 2: CHECK FULL
        // ==================================================

        @(posedge wr_clk);
        #1;

        $display("");
        $display("TEST 2: FULL CONDITION");
        $display("----------------------------------------");

        $display(
            "FULL = %b",
            full
        );

        if (full === 1'b1) begin

            $display("PASS: FIFO FULL after 16 writes");

        end
        else begin

            $display("ERROR: FIFO did not become FULL");

            errors = errors + 1;

        end


        // ==================================================
        // TEST 3: ATTEMPT 17TH WRITE
        // ==================================================

        $display("");
        $display("TEST 3: OVERFLOW PROTECTION");
        $display("----------------------------------------");

        @(negedge wr_clk);

        wr_en   = 1;
        wr_data = 8'hFF;

        #1;

        if (full === 1'b1) begin

            $display(
                "PASS: 17th write BLOCKED because FULL=1"
            );

        end
        else begin

            $display(
                "ERROR: FIFO accepted write while FULL"
            );

            errors = errors + 1;

        end

        @(negedge wr_clk);

        wr_en = 0;


        // ==================================================
        // WAIT FOR READ DOMAIN
        // ==================================================

        #100;


        // ==================================================
        // TEST 4: READ ALL 16 ENTRIES
        // ==================================================

        $display("");
        $display("TEST 4: READ 16 ENTRIES");
        $display("----------------------------------------");

       rd_en = 1;

for (i = 0; i < 16; i = i + 1) begin

    @(posedge rd_clk);

    #1;

    if (rd_data === expected_data[i]) begin

        $display(
            "READ  %2d | time=%0t | data=%02h | PASS",
            i,
            $time,
            rd_data
        );

    end
    else begin

        $display(
            "READ  %2d | time=%0t | data=%02h | ERROR | expected=%02h",
            i,
            $time,
            rd_data,
            expected_data[i]
        );

        errors = errors + 1;

    end

end

rd_en = 0;


        // ==================================================
        // WAIT FOR EMPTY
        // ==================================================

        #30;

        $display("");
        $display("TEST 5: EMPTY AFTER READING ALL DATA");
        $display("----------------------------------------");

        if (empty === 1'b1) begin

            $display("PASS: FIFO EMPTY");

        end
        else begin

            $display("ERROR: FIFO did not become EMPTY");

            errors = errors + 1;

        end


        // ==================================================
        // WAIT FOR WRITE DOMAIN CDC
        // ==================================================

        #50;


        // ==================================================
        // TEST 6: WRITE SECOND BATCH
        // ==================================================

        $display("");
        $display("TEST 6: POINTER WRAPAROUND");
        $display("----------------------------------------");

        for (i = 0; i < 16; i = i + 1) begin

            @(negedge wr_clk);

            if (!full) begin

                wr_en   = 1;
                wr_data = 8'h80 + i;

                expected_data[i] = wr_data;

                $display(
                    "WRITE2 %2d | time=%0t | data=%02h",
                    i,
                    $time,
                    wr_data
                );

            end
            else begin

                $display(
                    "ERROR: FIFO became FULL during second batch"
                );

                errors = errors + 1;

            end

        end

        @(negedge wr_clk);
        wr_en = 0;


        // ==================================================
        // WAIT FOR READ DOMAIN
        // ==================================================

        #100;


        // ==================================================
        // TEST 7: READ SECOND BATCH
        // ==================================================

        $display("");
        $display("TEST 7: READ AFTER WRAPAROUND");
        $display("----------------------------------------");

        rd_en = 1;

for (i = 0; i < 16; i = i + 1) begin

    @(posedge rd_clk);

    #1;

    if (rd_data === expected_data[i]) begin

        $display(
            "READ2 %2d | time=%0t | data=%02h | PASS",
            i,
            $time,
            rd_data
        );

    end
    else begin

        $display(
            "READ2 %2d | time=%0t | data=%02h | ERROR | expected=%02h",
            i,
            $time,
            rd_data,
            expected_data[i]
        );

        errors = errors + 1;

    end

end

rd_en = 0;


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #50;

        $display("");
        $display("========================================");
        $display("FINAL RESULTS");
        $display("========================================");

        $display(
            "Errors = %0d",
            errors
        );

        if (errors == 0) begin

            $display("");
            $display("========================================");
            $display("   FULL / WRAPAROUND TEST PASSED");
            $display("========================================");

        end
        else begin

            $display("");
            $display("========================================");
            $display("   FULL / WRAPAROUND TEST FAILED");
            $display("========================================");

        end

        $finish;

    end

endmodule
