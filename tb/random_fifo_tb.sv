`timescale 1ns/1ps

module random_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter PTR_WIDTH  = ADDR_WIDTH + 1;
    parameter FIFO_DEPTH = 16;

    // ==================================================
    // CLOCKS
    // ==================================================

    logic wr_clk;
    logic rd_clk;

    always #5 wr_clk = ~wr_clk;   // 10 ns
    always #7 rd_clk = ~rd_clk;   // 14 ns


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
    // SCOREBOARD MEMORY
    // ==================================================

    logic [DATA_WIDTH-1:0] expected_mem [0:1023];

    integer model_wr_ptr;
    integer model_rd_ptr;

    integer total_writes;
    integer total_reads;
    integer errors;


    // ==================================================
    // RANDOM CONTROL
    // ==================================================

    integer random_value;


    // ==================================================
    // WRITE SCOREBOARD
    // ==================================================

    always @(posedge wr_clk) begin

        if (!wr_reset) begin

            // Capture whether the DUT accepts this write
            if (wr_en && !full) begin

                expected_mem[model_wr_ptr] = wr_data;

                model_wr_ptr = model_wr_ptr + 1;

                if (model_wr_ptr == 1024)
                    model_wr_ptr = 0;

                total_writes = total_writes + 1;

                $display(
                    "WRITE ACCEPT | time=%0t | data=%02h | model_wr=%0d",
                    $time,
                    wr_data,
                    model_wr_ptr
                );

            end

        end

    end


    // ==================================================
    // READ SCOREBOARD
    // ==================================================

    always @(posedge rd_clk) begin

        if (!rd_reset) begin

            // Capture whether the DUT accepts this read
            if (rd_en && !empty) begin

                #1;

                if (rd_data !== expected_mem[model_rd_ptr]) begin

                    $display(
                        "READ ERROR  | time=%0t | expected=%02h | actual=%02h | model_rd=%0d",
                        $time,
                        expected_mem[model_rd_ptr],
                        rd_data,
                        model_rd_ptr
                    );

                    errors = errors + 1;

                end
                else begin

                    $display(
                        "READ PASS   | time=%0t | data=%02h | model_rd=%0d",
                        $time,
                        rd_data,
                        model_rd_ptr
                    );

                end

                model_rd_ptr = model_rd_ptr + 1;

                if (model_rd_ptr == 1024)
                    model_rd_ptr = 0;

                total_reads = total_reads + 1;

            end

        end

    end


    // ==================================================
    // RANDOM WRITE PROCESS
    // ==================================================

    initial begin

        wr_clk   = 0;
        wr_reset = 1;

        wr_en    = 0;
        wr_data  = 0;

        model_wr_ptr = 0;

        total_writes = 0;


        #35;

        wr_reset = 0;

        forever begin

            @(negedge wr_clk);

            random_value = $urandom_range(0, 99);

            if (random_value < 65) begin

                wr_en   = 1;
                wr_data = $urandom_range(0, 255);

            end
            else begin

                wr_en   = 0;

            end

        end

    end


    // ==================================================
    // RANDOM READ PROCESS
    // ==================================================

    initial begin

        rd_clk   = 0;
        rd_reset = 1;

        rd_en = 0;

        model_rd_ptr = 0;

        total_reads = 0;
        errors = 0;


        #35;

        rd_reset = 0;

        forever begin

            @(negedge rd_clk);

            random_value = $urandom_range(0, 99);

            if (random_value < 60)
                rd_en = 1;
            else
                rd_en = 0;

        end

    end


    // ==================================================
    // SIMULATION CONTROL
    // ==================================================

    initial begin

        $dumpfile("sim/random_fifo.vcd");
        $dumpvars(0, random_fifo_tb);


        $display("");
        $display("==============================================");
        $display("        RANDOMIZED ASYNC FIFO TEST");
        $display("==============================================");
        $display("Write Clock = 10 ns");
        $display("Read Clock  = 14 ns");
        $display("FIFO Depth  = 16");
        $display("Data Width  = 8");
        $display("==============================================");
        $display("");


        // Run randomized test
        #10000;


        // Stop traffic
        wr_en = 0;
        rd_en = 0;


        // Allow FIFO to drain
        #3000;


        $display("");
        $display("==============================================");
        $display("        RANDOM TEST FINAL RESULTS");
        $display("==============================================");

        $display("Total accepted writes = %0d", total_writes);
        $display("Total accepted reads  = %0d", total_reads);
        $display("Total errors          = %0d", errors);


        if (errors == 0) begin

            $display("");
            $display("==============================================");
            $display("       RANDOMIZED FIFO TEST PASSED");
            $display("==============================================");

        end
        else begin

            $display("");
            $display("==============================================");
            $display("       RANDOMIZED FIFO TEST FAILED");
            $display("==============================================");

        end


        $finish;

    end

endmodule
