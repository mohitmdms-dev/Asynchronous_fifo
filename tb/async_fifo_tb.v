`timescale 1ns/1ps

module async_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    reg wclk;
    reg rclk;
    reg wrst_n;
    reg rrst_n;

    reg winc;
    reg rinc;
    reg [DATA_WIDTH-1:0] wdata;

    wire [DATA_WIDTH-1:0] rdata;
    wire wfull;
    wire rempty;

    async_fifo_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wclk(wclk),
        .rclk(rclk),
        .wrst_n(wrst_n),
        .rrst_n(rrst_n),
        .winc(winc),
        .rinc(rinc),
        .wdata(wdata),
        .rdata(rdata),
        .wfull(wfull),
        .rempty(rempty)
    );

    initial begin
        wclk = 0;
        forever #5 wclk = ~wclk;   // 100 MHz
    end

    initial begin
        rclk = 0;
        forever #7 rclk = ~rclk;   // slower read clock
    end

    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        wrst_n = 0;
        rrst_n = 0;
        winc = 0;
        rinc = 0;
        wdata = 0;

        #30;
        wrst_n = 1;
        rrst_n = 1;

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);
        write_data(8'h44);
        write_data(8'h55);

        #80;

        read_data();
        read_data();
        read_data();
        read_data();
        read_data();

        #100;

        repeat (20) begin
            write_data($random);
        end

        #100;

        repeat (20) begin
            read_data();
        end

        #200;
        $finish;
    end

    task write_data;
        input [DATA_WIDTH-1:0] data;
        begin
            @(posedge wclk);
            if (!wfull) begin
                winc <= 1;
                wdata <= data;
            end

            @(posedge wclk);
            winc <= 0;
        end
    endtask

    task read_data;
        begin
            @(posedge rclk);
            if (!rempty) begin
                rinc <= 1;
            end

            @(posedge rclk);
            rinc <= 0;
        end
    endtask

endmodule