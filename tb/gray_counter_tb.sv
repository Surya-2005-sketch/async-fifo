`timescale 1ns/1ps

module gray_counter_tb;

    parameter PTR_WIDTH = 5;

    logic clk;
    logic reset;
    logic enable;

    logic [PTR_WIDTH-1:0] binary_count;
    logic [PTR_WIDTH-1:0] gray_count;

    gray_counter #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .binary_count(binary_count),
        .gray_count(gray_count)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/gray_counter.vcd");
        $dumpvars(0, gray_counter_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        // Hold reset
        #12;

        reset = 0;
        enable = 1;

        // Count for 20 clock cycles
        #200;

        enable = 0;

        #20;

        $finish;
    end

    // Display values whenever binary count changes
   always @(posedge clk) begin
    #1;

    $display(
        "Time=%0t | Binary=%05b | Gray=%05b",
        $time,
        binary_count,
        gray_count
    );
end

endmodule
