`timescale 1ns/1ps

module async_fifo_tb;

    reg        wclk = 0, rclk = 0;
    reg        wrst_n = 0, rrst_n = 0;
    reg        winc = 0, rinc = 0;
    reg  [7:0] wdata = 0;
    wire [7:0] rdata;
    wire       wfull, rempty;

    async_fifo_top #(.DATA_WIDTH(8), .ADDR_WIDTH(4)) dut (
        .wclk(wclk), .rclk(rclk), .wrst_n(wrst_n), .rrst_n(rrst_n),
        .winc(winc), .rinc(rinc), .wdata(wdata),
        .rdata(rdata), .wfull(wfull), .rempty(rempty)
    );

    // 1. Clocks: 100 MHz write, ~71 MHz read
    always #5 wclk = ~wclk;
    always #7 rclk = ~rclk;

    // 2. Scoreboard: a copy of every word the FIFO accepts
    reg [7:0] expected [0:1023];
    integer   wr_count = 0, rd_count = 0, errors = 0;

    always @(posedge wclk)
        if (winc && !wfull) begin                     // write accepted
            expected[wr_count % 1024] = wdata;
            wr_count = wr_count + 1;
        end

    always @(posedge rclk)
        if (rinc && !rempty) begin                    // read accepted
            if (rdata !== expected[rd_count % 1024]) begin
                $display("ERROR: read %0d got %h, expected %h",
                         rd_count, rdata, expected[rd_count % 1024]);
                errors = errors + 1;
            end
            rd_count = rd_count + 1;
        end

    // 3. Random stimulus: try to write / read on about half the cycles
    reg do_write = 0, do_read = 0;

    always @(posedge wclk) begin
        winc  <= do_write & $random;
        wdata <= $random;
    end

    always @(posedge rclk)
        rinc <= do_read & $random;

    // 4. Test sequence
    initial begin
        #20 wrst_n = 1; rrst_n = 1;

        // Test 1: only write -> FIFO must fill up and set wfull
        do_write = 1;
        #1000 do_write = 0;
        #50;
        if (!wfull || wr_count != 16) begin
            $display("ERROR: FIFO did not stop at 16 words"); errors = errors + 1;
        end

        // Test 2: only read -> FIFO must drain and set rempty
        do_read = 1;
        #1000 do_read = 0;
        #50;
        if (!rempty || rd_count != 16) begin
            $display("ERROR: FIFO did not empty correctly"); errors = errors + 1;
        end

        // Test 3: read and write at the same time
        do_write = 1; do_read = 1;
        #50000 do_write = 0;
        #2000  do_read = 0;                           // drain what is left
        #100;

        // 5. Result
        $display("Words written: %0d, words read: %0d", wr_count, rd_count);
        if (errors == 0 && wr_count == rd_count) $display("TEST PASSED");
        else                                     $display("TEST FAILED (%0d errors)", errors);
        $finish;
    end

endmodule