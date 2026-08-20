`timescale 1ns/1ps

module gray_transition_tb;

    parameter WIDTH = 5;

    logic clk;
    logic reset;
    logic enable;

    logic [WIDTH-1:0] binary_count;
    logic [WIDTH-1:0] gray_count;

    logic [WIDTH-1:0] previous_gray;

    integer bit_changes;
    integer i;

    // ==================================================
    // DUT
    // ==================================================

    gray_counter #(
        .PTR_WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .binary_count(binary_count),
        .gray_count(gray_count)
    );


    // ==================================================
    // CLOCK
    // ==================================================

    always #5 clk = ~clk;


    // ==================================================
    // GRAY CODE CHECKER
    // ==================================================

    always @(posedge clk) begin

        if (!reset && enable) begin

            #1;

            bit_changes = 0;

            for (i = 0; i < WIDTH; i = i + 1) begin

                if (gray_count[i] != previous_gray[i])
                    bit_changes = bit_changes + 1;

            end

            if (bit_changes == 1) begin

                $display(
                    "PASS | time=%0t | Binary=%05b | Gray=%05b | Bit changes=%0d",
                    $time,
                    binary_count,
                    gray_count,
                    bit_changes
                );

            end
            else begin

                $display(
                    "FAIL | time=%0t | Binary=%05b | Gray=%05b | Bit changes=%0d",
                    $time,
                    binary_count,
                    gray_count,
                    bit_changes
                );

            end

            previous_gray = gray_count;

        end

    end


    // ==================================================
    // TEST
    // ==================================================

    initial begin

        $dumpfile("sim/gray_transition.vcd");
        $dumpvars(0, gray_transition_tb);

        clk = 0;
        reset = 1;
        enable = 0;

        previous_gray = 0;

        $display("");
        $display("==============================================");
        $display("       GRAY CODE TRANSITION VERIFICATION");
        $display("==============================================");
        $display("");
        $display("Checking that only ONE Gray-code bit changes");
        $display("between consecutive pointer values.");
        $display("");


        // Reset
        #20;

        reset = 0;
        enable = 1;


        // Run through many pointer transitions
        repeat (32)
            @(posedge clk);


        enable = 0;

        #20;

        $display("");
        $display("==============================================");
        $display("GRAY CODE VERIFICATION COMPLETE");
        $display("==============================================");

        $finish;

    end

endmodule
