module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4,
    parameter PTR_WIDTH  = ADDR_WIDTH + 1,
    parameter FIFO_DEPTH = 16
)(
    // --------------------------------------------------
    // Write clock domain
    // --------------------------------------------------

    input  logic                  wr_clk,
    input  logic                  wr_reset,

    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,

    output logic                  full,


    // --------------------------------------------------
    // Read clock domain
    // --------------------------------------------------

    input  logic                  rd_clk,
    input  logic                  rd_reset,

    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,

    output logic                  empty
);


    // ==================================================
    // WRITE POINTER
    // ==================================================

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;


    // ==================================================
    // READ POINTER
    // ==================================================

    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;


    // ==================================================
    // SYNCHRONIZED POINTERS
    // ==================================================

    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;


    // ==================================================
    // NEXT STATUS
    // ==================================================

    logic full_next;
    logic empty_next;


    // ==================================================
    // ACTUAL MEMORY ENABLES
    // ==================================================

    logic write_do;
    logic read_do;

    assign write_do = wr_en && !full;
    assign read_do  = rd_en && !empty;


    // ==================================================
    // WRITE POINTER NEXT VALUE
    // ==================================================

    assign wr_ptr_bin_next =
        write_do
        ? wr_ptr_bin + 1'b1
        : wr_ptr_bin;

    assign wr_ptr_gray_next =
        wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1);


    // ==================================================
    // READ POINTER NEXT VALUE
    // ==================================================

    assign rd_ptr_bin_next =
        read_do
        ? rd_ptr_bin + 1'b1
        : rd_ptr_bin;

    assign rd_ptr_gray_next =
        rd_ptr_bin_next ^ (rd_ptr_bin_next >> 1);


    // ==================================================
    // WRITE POINTER REGISTERS
    // ==================================================

    always_ff @(posedge wr_clk or posedge wr_reset) begin

        if (wr_reset) begin
            wr_ptr_bin  <= '0;
            wr_ptr_gray <= '0;
        end
        else begin
            wr_ptr_bin  <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;
        end

    end


    // ==================================================
    // READ POINTER REGISTERS
    // ==================================================

    always_ff @(posedge rd_clk or posedge rd_reset) begin

        if (rd_reset) begin
            rd_ptr_bin  <= '0;
            rd_ptr_gray <= '0;
        end
        else begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
        end

    end


    // ==================================================
    // READ POINTER → WRITE DOMAIN
    // ==================================================

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_sync_ff1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_sync_ff2;


    always_ff @(posedge wr_clk or posedge wr_reset) begin

        if (wr_reset) begin
            rd_sync_ff1 <= '0;
            rd_sync_ff2 <= '0;
        end
        else begin
            rd_sync_ff1 <= rd_ptr_gray;
            rd_sync_ff2 <= rd_sync_ff1;
        end

    end


    assign rd_ptr_gray_sync = rd_sync_ff2;


    // ==================================================
    // WRITE POINTER → READ DOMAIN
    // ==================================================

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_sync_ff1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_sync_ff2;


    always_ff @(posedge rd_clk or posedge rd_reset) begin

        if (rd_reset) begin
            wr_sync_ff1 <= '0;
            wr_sync_ff2 <= '0;
        end
        else begin
            wr_sync_ff1 <= wr_ptr_gray;
            wr_sync_ff2 <= wr_sync_ff1;
        end

    end


    assign wr_ptr_gray_sync = wr_sync_ff2;


    // ==================================================
    // FULL DETECTION
    // ==================================================

    assign full_next =
        (wr_ptr_gray_next ==
        {
            ~rd_ptr_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2],
             rd_ptr_gray_sync[PTR_WIDTH-3:0]
        });


    // ==================================================
    // FULL REGISTER
    // ==================================================

    always_ff @(posedge wr_clk or posedge wr_reset) begin

        if (wr_reset)
            full <= 1'b0;
        else
            full <= full_next;
    end


    // ==================================================
    // EMPTY DETECTION
    // ==================================================

    assign empty_next =
        (rd_ptr_gray_next == wr_ptr_gray_sync);


    // ==================================================
    // EMPTY REGISTER
    // ==================================================

    always_ff @(posedge rd_clk or posedge rd_reset) begin

        if (rd_reset)
            empty <= 1'b1;
        else
            empty <= empty_next;
    end


    // ==================================================
    // FIFO MEMORY
    // ==================================================

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];


    // --------------------------------------------------
    // WRITE MEMORY
    // --------------------------------------------------

    always_ff @(posedge wr_clk) begin

        if (write_do)
            mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= wr_data;

    end


    // --------------------------------------------------
    // READ MEMORY
    // --------------------------------------------------

    always_ff @(posedge rd_clk) begin

        if (read_do)
            rd_data <= mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

    end


endmodule
