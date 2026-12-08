
`timescale 1ns/1ps

module tb_spi_busy;

    reg clk;
    reg rst;
    reg start;
    reg miso;
    reg [7:0] tx_data;

    wire [7:0] rx_data;
    wire busy, done, sclk, mosi, cs_n;

    integer rising_edges;
    integer done_count;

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

    // System clock: 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Count SPI rising edges
    always @(posedge sclk) begin
        if (!cs_n)
            rising_edges = rising_edges + 1;
    end

    // Count completed transactions
    always @(posedge clk) begin
        if (done)
            done_count = done_count + 1;
    end

    initial begin

        $dumpfile("sim/spi_busy.vcd");
        $dumpvars(0, tb_spi_busy);

        // Monitor signals from the beginning
        $monitor("TIME=%0t | START=%b | BUSY=%b | DONE=%b | SCLK=%b | BIT_COUNT=%d",
                 $time, start, busy, done, sclk, dut.bit_count);

        // Initial values
        rst = 1;
        start = 0;
        miso = 0;
        tx_data = 8'b10110010;

        rising_edges = 0;
        done_count = 0;

        // Reset
        #20;
        rst = 0;

        #12;

        // Start transaction
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait until two bits are sampled
        wait (dut.bit_count == 2);

        // Assert START again while BUSY
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for completion
        wait (done == 1);
        #1;

        // Wait for IDLE
        @(negedge clk);
        @(negedge clk);

        $display("--------------------------------");
        $display("SPI BUSY CONDITION TEST");
        $display("--------------------------------");

        $display("Rising SCLK edges = %0d", rising_edges);
        $display("Completed transactions = %0d", done_count);
        $display("BUSY = %b", busy);
        $display("CS_N = %b", cs_n);

        if (rising_edges == 8 &&
            done_count == 1 &&
            busy == 0 &&
            cs_n == 1)
            $display("PASS: START IGNORED WHILE BUSY");
        else
            $display("FAIL: BUSY CONDITION TEST");

        $display("--------------------------------");

        $finish;
    end

    // Timeout protection
    initial begin
        #2000;
        $display("ERROR: SIMULATION TIMEOUT");
        $display("BUSY=%b DONE=%b BIT_COUNT=%d CS_N=%b",
                 busy, done, dut.bit_count, cs_n);
        $finish;
    end

endmodule
