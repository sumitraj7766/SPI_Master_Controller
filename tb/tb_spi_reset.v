
`timescale 1ns/1ps

module tb_spi_reset;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] tx_data;
    reg miso;

    wire [7:0] rx_data;
    wire busy;
    wire done;
    wire sclk;
    wire mosi;
    wire cs_n;

    integer rising_edges;

    // DUT
    spi_master #(
        .HALF_PERIOD(3)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_data(tx_data),
        .miso(miso),
        .rx_data(rx_data),
        .busy(busy),
        .done(done),
        .sclk(sclk),
        .mosi(mosi),
        .cs_n(cs_n)
    );

    // 10 ns system clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Count rising SCLK edges during transfer
    always @(posedge sclk) begin
        if (!cs_n)
            rising_edges = rising_edges + 1;
    end

    initial begin

        $dumpfile("sim/spi_reset.vcd");
        $dumpvars(0, tb_spi_reset);

        rst = 1;
        start = 0;
        tx_data = 8'b10110010;
        miso = 0;
        rising_edges = 0;

        // Release initial reset
        #20;
        rst = 0;

        // Start SPI transaction
        #10;
        start = 1;

        #10;
        start = 0;

        // Wait until 3 bits have been sampled
        wait (rising_edges == 3);

        // Assert reset during active transfer
        @(negedge clk);
        rst = 1;

        // Wait for synchronous reset
        @(posedge clk);
        #1;

        $display("-----------------------------");
        $display("SPI RESET TEST");
        $display("-----------------------------");

        $display("BUSY     = %b", busy);
        $display("DONE     = %b", done);
        $display("CS_N     = %b", cs_n);
        $display("SCLK     = %b", sclk);
        $display("MOSi     = %b", mosi);
        $display("RX_DATA  = %b", rx_data);

        if (busy == 0 &&
            done == 0 &&
            cs_n == 1 &&
            sclk == 0 &&
            mosi == 0 &&
            rx_data == 0) begin

            $display("PASS: RESET VERIFICATION");

        end
        else begin

            $display("FAIL: RESET VERIFICATION");

        end

        // Release reset
        @(negedge clk);
        rst = 0;

        #20;

        if (busy == 0 && cs_n == 1)
            $display("PASS: CONTROLLER REMAINS IDLE");
        else
            $display("FAIL: CONTROLLER IDLE CHECK");

        $display("-----------------------------");

        $finish;
    end

    // Timeout
    initial begin
        #2000;
        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule
