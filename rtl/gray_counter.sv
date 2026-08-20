module gray_counter #(
    parameter PTR_WIDTH = 5
)(
    input  logic                  clk,
    input  logic                  reset,
    input  logic                  enable,

    output logic [PTR_WIDTH-1:0]  binary_count,
    output logic [PTR_WIDTH-1:0]  gray_count
);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            binary_count <= '0;
        end
        else if (enable) begin
            binary_count <= binary_count + 1'b1;
        end
    end

    always_comb begin
        gray_count = binary_count ^ (binary_count >> 1);
    end

endmodule
