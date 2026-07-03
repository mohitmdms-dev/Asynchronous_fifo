module sync_ptr #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [ADDR_WIDTH:0]   ptr_in,
    output reg  [ADDR_WIDTH:0]   ptr_out
);

    reg [ADDR_WIDTH:0] ptr_mid;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptr_mid <= 0;
            ptr_out <= 0;
        end
        else begin
            ptr_mid <= ptr_in;
            ptr_out <= ptr_mid;
        end
    end

endmodule