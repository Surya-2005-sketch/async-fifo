module read_pointer #(
    parameter PTR_WIDTH = 5
)(
    input  logic                 rd_clk,
    input  logic                 reset,
    input  logic                 rd_en,

    output logic [PTR_WIDTH-1:0] rd_ptr_bin,
    output logic [PTR_WIDTH-1:0] rd_ptr_gray
);

    always_ff @(posedge rd_clk or posedge reset) begin
        if (reset) begin
            rd_ptr_bin <= '0;
        end
        else if (rd_en) begin
            rd_ptr_bin <= rd_ptr_bin + 1'b1;
        end
    end

    always_comb begin
        rd_ptr_gray = rd_ptr_bin ^ (rd_ptr_bin >> 1);
    end

endmodule
