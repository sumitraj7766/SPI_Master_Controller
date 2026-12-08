
`timescale 1ns/1ps

module tb_spi_mode0_timing;

    reg clk;
    reg rst;
    reg enable;
    reg tick;

    wire sclk;
    wire tx_shift;
    wire rx_sample;
    wire transfer_done;
    wire [3:0] bit_count;

    integer done_count = 0;
    integer tx_count = 0;
    integer rx_count = 0;

    spi_mode0_timing dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .tick(tick),
        .sclk(sclk),
        .tx_shift(tx_shift),
        .rx_sample(rx_sample),
        .transfer_done(transfer_done),
        .bit_count(bit_count)
    );

    // 10 ns system clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Count control events
    always @(posedge clk) begin
        if (transfer_done)
            done_count = done_count + 1;

        if (tx_shift)
            tx_count = tx_count + 1;

        if (rx_sample)
            rx_count = rx_count + 1;
    end

    initial begin
        $dumpfile("sim/spi_mode0_timing.vcd");
        $dumpvars(0, tb_spi_mode0_timing);

        $monitor("Time=%0t | enable=%b | tick=%b | sclk=%b | bit_count=%d | rx_sample=%b | tx_shift=%b | done=%b",
            $time, enable, tick, sclk, bit_count,
            rx_sample, tx_shift, transfer_done);

        rst = 1;
        enable = 0;
        tick = 0;

        #20;
        rst = 0;

        #10;
        enable = 1;

        // Generate 16 timing pulses:
        // 8 rising edges + 8 falling edges
        repeat (16) begin
            @(negedge clk);
            tick = 1;

            @(negedge clk);
            tick = 0;
        end

        #10;

        $display("--------------------------------");
        $display("Final SCLK       = %b", sclk);
        $display("Final bit_count  = %d", bit_count);
        $display("RX sample count  = %d", rx_count);
        $display("TX shift count   = %d", tx_count);
        $display("Done count       = %d", done_count);

        if (bit_count == 8 &&
            sclk == 0 &&
            rx_count == 8 &&
            tx_count == 7 &&
            done_count == 1)
            $display("PASS: SPI MODE 0 TIMING VERIFIED");
        else
            $display("FAIL: SPI MODE 0 TIMING ERROR");

        $finish;
    end

endmodule
