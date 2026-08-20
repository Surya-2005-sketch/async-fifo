`timescale 1ns/1ps

module write_pointer_tb;

    parameter PTR_WIDTH = 5;

    logic wr_clk;
    logic reset;
    logic wr_en;

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    write_pointer #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .wr_clk(wr_clk),
        .reset(reset),
        .wr_en(wr_en),
        .wr_ptr_bin(wr_ptr_bin),
        .wr_ptr_gray(wr_ptr_gray)
    );

    // 10 ns write clock
    always #5 wr_clk = ~wr_clk;

    initial begin

        $dumpfile("sim/write_pointer.vcd");
        $dumpvars(0, write_pointer_tb);

        wr_clk = 0;
        reset  = 1;
        wr_en  = 0;

        // Reset
        #12;

        reset = 0;

        // Enable writing
        wr_en = 1;

        // Write for 20 clock cycles
        #200;

        // Stop writing
        wr_en = 0;

        #20;

        $finish;

    end

    always @(posedge wr_clk) begin
        #1;

        $display(
            "Time=%0t | WR_EN=%b | Binary=%05b | Gray=%05b",
            $time,
            wr_en,
            wr_ptr_bin,
            wr_ptr_gray
        );
    end

endmodule
