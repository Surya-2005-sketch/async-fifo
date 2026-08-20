`timescale 1ns/1ps

module read_pointer_tb;

    parameter PTR_WIDTH = 5;

    logic rd_clk;
    logic reset;
    logic rd_en;

    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    read_pointer #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .rd_clk(rd_clk),
        .reset(reset),
        .rd_en(rd_en),
        .rd_ptr_bin(rd_ptr_bin),
        .rd_ptr_gray(rd_ptr_gray)
    );

    // 14 ns read clock
    always #7 rd_clk = ~rd_clk;

    initial begin

        $dumpfile("sim/read_pointer.vcd");
        $dumpvars(0, read_pointer_tb);

        rd_clk = 0;
        reset  = 1;
        rd_en  = 0;

        // Reset
        #15;

        reset = 0;

        // Enable reading
        rd_en = 1;

        // Read for approximately 20 cycles
        #280;

        // Stop reading
        rd_en = 0;

        #30;

        $finish;

    end

    always @(posedge rd_clk) begin
        #1;

        $display(
            "Time=%0t | RD_EN=%b | Binary=%05b | Gray=%05b",
            $time,
            rd_en,
            rd_ptr_bin,
            rd_ptr_gray
        );
    end

endmodule
