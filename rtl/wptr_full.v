module wptr_full #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                wclk,
    input  wire                wrst_n,
    input  wire                winc,

    input  wire [ADDR_WIDTH:0] wq2_rptr,

    output wire [ADDR_WIDTH-1:0] waddr,
    output reg  [ADDR_WIDTH:0]   wptr,
    output reg                   wfull
);

    reg  [ADDR_WIDTH:0] wbin;

    wire [ADDR_WIDTH:0] wbin_next;
    wire [ADDR_WIDTH:0] wgray_next;
    wire                wfull_next;

    assign waddr = wbin[ADDR_WIDTH-1:0];

    assign wbin_next  = wbin + (winc && !wfull);
    assign wgray_next = (wbin_next >> 1) ^ wbin_next;

    assign wfull_next =
        (wgray_next == {~wq2_rptr[ADDR_WIDTH:ADDR_WIDTH-1],
                         wq2_rptr[ADDR_WIDTH-2:0]});

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n) begin
            wbin  <= 0;
            wptr  <= 0;
            wfull <= 0;
        end
        else begin
            wbin  <= wbin_next;
            wptr  <= wgray_next;
            wfull <= wfull_next;
        end
    end

endmodule