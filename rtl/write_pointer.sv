module write_pointer #(
    parameter PTR_WIDTH = 5
)(
    input  logic                  wr_clk,
    input  logic                  reset,
    input  logic                  wr_en,

    output logic [PTR_WIDTH-1:0]  wr_ptr_bin,
    output logic [PTR_WIDTH-1:0]  wr_ptr_gray
);

    always_ff @(posedge wr_clk or posedge reset) begin
        if (reset) begin
            wr_ptr_bin <= '0;
        end
        else if (wr_en) begin
            wr_ptr_bin <= wr_ptr_bin + 1'b1;
        end
    end

    always_comb begin
        wr_ptr_gray = wr_ptr_bin ^ (wr_ptr_bin >> 1);
    end

endmodule
