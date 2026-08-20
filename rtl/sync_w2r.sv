module sync_w2r #(
    parameter PTR_WIDTH = 5
)(
    input  logic                 rd_clk,
    input  logic                 reset,

    input  logic [PTR_WIDTH-1:0] wr_ptr_gray,

    output logic [PTR_WIDTH-1:0] wr_ptr_gray_sync
);

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] sync_ff1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] sync_ff2;

    always_ff @(posedge rd_clk or posedge reset) begin
        if (reset) begin
            sync_ff1         <= '0;
            sync_ff2         <= '0;
        end
        else begin
            sync_ff1         <= wr_ptr_gray;
            sync_ff2         <= sync_ff1;
        end
    end

    assign wr_ptr_gray_sync = sync_ff2;

endmodule
