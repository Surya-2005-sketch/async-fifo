module fifo_memory #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4,
    parameter FIFO_DEPTH = 16
)(
    input  logic                  wr_clk,
    input  logic                  rd_clk,

    input  logic                  wr_en,
    input  logic                  rd_en,

    input  logic [ADDR_WIDTH-1:0] wr_addr,
    input  logic [ADDR_WIDTH-1:0] rd_addr,

    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic [DATA_WIDTH-1:0] rd_data
);

    // --------------------------------------------------
    // FIFO storage
    // --------------------------------------------------

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];


    // --------------------------------------------------
    // WRITE PORT
    // --------------------------------------------------

    always_ff @(posedge wr_clk) begin

        if (wr_en) begin
            mem[wr_addr] <= wr_data;
        end

    end


    // --------------------------------------------------
    // READ PORT
    // --------------------------------------------------

    always_ff @(posedge rd_clk) begin

        if (rd_en) begin
            rd_data <= mem[rd_addr];
        end

    end

endmodule
