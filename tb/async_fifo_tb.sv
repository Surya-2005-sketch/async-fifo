`timescale 1ns/1ps

module async_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter PTR_WIDTH  = 5;
    parameter FIFO_DEPTH = 16;

    // ==================================================
    // CLOCKS
    // ==================================================

    logic wr_clk;
    logic rd_clk;

    // Write clock = 10 ns
    always #5 wr_clk = ~wr_clk;

    // Read clock = 14 ns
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
    // REFERENCE QUEUE
    // ==================================================

    logic [DATA_WIDTH-1:0] expected_queue [0:FIFO_DEPTH-1];

    integer write_count;
    integer read_count;
    integer error_count;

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
    // INITIALIZATION
    // ==================================================

    initial begin

        $dumpfile("sim/async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        wr_clk = 0;
        rd_clk = 0;

        wr_reset = 1;
        rd_reset = 1;

        wr_en = 0;
        rd_en = 0;

        wr_data = 0;

        write_count = 0;
        read_count = 0;
        error_count = 0;


        // ==================================================
        // RESET
        // ==================================================

        #30;

        wr_reset = 0;
        rd_reset = 0;

        $display("");
        $display("========================================");
        $display("ASYNC FIFO VERIFICATION");
        $display("========================================");
        $display("Write Clock = 10 ns");
        $display("Read Clock  = 14 ns");
        $display("FIFO Depth  = 16");
        $display("Data Width  = 8");
        $display("========================================");


        // ==================================================
        // WRITE 8 VALUES
        // ==================================================

        repeat (8) begin

            @(negedge wr_clk);

            if (!full) begin

                wr_en = 1;
                wr_data = 8'hA0 + write_count;

                expected_queue[write_count] = wr_data;

                write_count = write_count + 1;

                $display(
                    "WRITE | time=%0t | data=%02h",
                    $time,
                    wr_data
                );

            end

        end

        @(negedge wr_clk);

        wr_en = 0;


        // ==================================================
        // WAIT FOR CDC
        // ==================================================

        #100;


        // ==================================================
// READ ALL WRITTEN DATA
// ==================================================

rd_en = 1;

repeat (8) begin

    @(posedge rd_clk);

    #1;

    if (rd_data === expected_queue[read_count]) begin

        $display(
            "READ  | time=%0t | data=%02h | PASS",
            $time,
            rd_data
        );

    end
    else begin

        $display(
            "READ  | time=%0t | data=%02h | ERROR | expected=%02h",
            $time,
            rd_data,
            expected_queue[read_count]
        );

        error_count = error_count + 1;

    end

    read_count = read_count + 1;

end

rd_en = 0;

        // ==================================================
        // FINAL RESULTS
        // ==================================================

        #50;

        $display("");
        $display("========================================");
        $display("VERIFICATION RESULTS");
        $display("========================================");

        $display("Total Writes : %0d", write_count);
        $display("Total Reads  : %0d", read_count);
        $display("Errors       : %0d", error_count);

        if (error_count == 0 &&
            write_count == 8 &&
            read_count == 8) begin

            $display("");
            $display("========================================");
            $display("       ASYNC FIFO TEST PASSED");
            $display("========================================");

        end
        else begin

            $display("");
            $display("========================================");
            $display("       ASYNC FIFO TEST FAILED");
            $display("========================================");

        end

        $finish;

    end

endmodule
