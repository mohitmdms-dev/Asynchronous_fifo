module async_fifo_top
#(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)
(
    input wire wclk,
    input wire rclk,
    input wire wrst_n,
    input wire rrst_n,

    input wire winc,
    input wire rinc,
    input wire [DATA_WIDTH-1:0] wdata,

    output wire [DATA_WIDTH-1:0] rdata,
    output wire wfull,
    output wire rempty
);

wire [ADDR_WIDTH:0] wptr;
    wire [ADDR_WIDTH:0] rptr;
    wire [ADDR_WIDTH:0] wq2_rptr;
    wire [ADDR_WIDTH:0] rq2_wptr;

    wire [ADDR_WIDTH-1:0] waddr;
    wire [ADDR_WIDTH-1:0] raddr;

fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) fifo_mem_inst (
        .wclk(wclk),
        .winc(winc),
        .wfull(wfull),
        .waddr(waddr),
        .raddr(raddr),
        .wdata(wdata),
        .rdata(rdata)
    );

 sync_ptr #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) sync_r2w (
        .clk(wclk),
        .rst_n(wrst_n),
        .ptr_in(rptr),
        .ptr_out(wq2_rptr)
    );

    sync_ptr #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) sync_w2r (
        .clk(rclk),
        .rst_n(rrst_n),
        .ptr_in(wptr),
        .ptr_out(rq2_wptr)
    );

    wptr_full #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) wptr_full_inst (
        .wclk(wclk),
        .wrst_n(wrst_n),
        .winc(winc),
        .wq2_rptr(wq2_rptr),
        .waddr(waddr),
        .wptr(wptr),
        .wfull(wfull)
    );

    rptr_empty #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) rptr_empty_inst (
        .rclk(rclk),
        .rrst_n(rrst_n),
        .rinc(rinc),
        .rq2_wptr(rq2_wptr),
        .raddr(raddr),
        .rptr(rptr),
        .rempty(rempty)
    );

    
endmodule