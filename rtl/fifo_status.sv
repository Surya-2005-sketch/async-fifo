module fifo_status #(
    parameter PTR_WIDTH = 5
)(
    input  logic [PTR_WIDTH-1:0] wr_ptr_bin,
    input  logic [PTR_WIDTH-1:0] wr_ptr_gray,

    input  logic [PTR_WIDTH-1:0] rd_ptr_bin,
    input  logic [PTR_WIDTH-1:0] rd_ptr_gray,

    input  logic [PTR_WIDTH-1:0] rd_ptr_gray_sync,
    input  logic [PTR_WIDTH-1:0] wr_ptr_gray_sync,

    input  logic                 wr_en,
    input  logic                 rd_en,

    input  logic                 full,
    input  logic                 empty,

    output logic [PTR_WIDTH-1:0] wr_ptr_bin_next,
    output logic [PTR_WIDTH-1:0] wr_ptr_gray_next,

    output logic [PTR_WIDTH-1:0] rd_ptr_bin_next,
    output logic [PTR_WIDTH-1:0] rd_ptr_gray_next,

    output logic                 full_next,
    output logic                 empty_next
);

    // --------------------------------------------------
    // Next binary write pointer
    // --------------------------------------------------

    assign wr_ptr_bin_next =
        (wr_en && !full)
        ? wr_ptr_bin + 1'b1
        : wr_ptr_bin;


    // --------------------------------------------------
    // Next Gray write pointer
    // --------------------------------------------------

    assign wr_ptr_gray_next =
        wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1);


    // --------------------------------------------------
    // Next binary read pointer
    // --------------------------------------------------

    assign rd_ptr_bin_next =
        (rd_en && !empty)
        ? rd_ptr_bin + 1'b1
        : rd_ptr_bin;


    // --------------------------------------------------
    // Next Gray read pointer
    // --------------------------------------------------

    assign rd_ptr_gray_next =
        rd_ptr_bin_next ^ (rd_ptr_bin_next >> 1);


    // --------------------------------------------------
    // FULL detection
    //
    // Full occurs when the next write Gray pointer
    // equals the synchronized read pointer with its
    // two MSBs inverted.
    // --------------------------------------------------

    assign full_next =
        (wr_ptr_gray_next ==
         {
             ~rd_ptr_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2],
              rd_ptr_gray_sync[PTR_WIDTH-3:0]
         });


    // --------------------------------------------------
    // EMPTY detection
    // --------------------------------------------------

    assign empty_next =
        (rd_ptr_gray_next == wr_ptr_gray_sync);

endmodule
