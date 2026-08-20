module sync_r2w #(
    parameter PTR_WIDTH = 5
)(
    input  logic                 wr_clk,
    input  logic                 reset,

    input  logic [PTR_WIDTH-1:0] rd_ptr_gray,

    output logic [PTR_WIDTH-1:0] rd_ptr_gray_sync
);

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] sync_ff1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] sync_ff2;

    always_ff @(posedge wr_clk or posedge reset) begin
        if (reset) begin
            sync_ff1         <= '0;
            sync_ff2         <= '0;
        end
        else begin
            sync_ff1         <= rd_ptr_gray;
            sync_ff2         <= sync_ff1;
        end
    end

    assign rd_ptr_gray_sync = sync_ff2;

endmodule
