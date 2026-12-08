
`timescale 1ns/1ps

module tb_spi_clock_divider;

    reg clk;
    reg rst;
    reg enable;
    wire tick;

    integer tick_count = 0;

    spi_clock_divider #(
        .HALF_PERIOD(3)
    ) dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .tick(tick)
    );

    // 10 ns clock period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Count generated tick pulses
    always @(negedge clk) begin
        if (tick)
            tick_count = tick_count + 1;
    end

    initial begin
        $dumpfile("sim/clock_divider.vcd");
        $dumpvars(0, tb_spi_clock_divider);

        $monitor("Time=%0t | rst=%b | enable=%b | count=%d | tick=%b",
                 $time, rst, enable, dut.count, tick);

        rst = 1;
        enable = 0;

        #20;
        rst = 0;

        #10;
        enable = 1;

        #100;
        enable = 0;

        #20;
        $display("Total tick pulses = %0d", tick_count);
        $display("CLOCK DIVIDER TEST COMPLETED");
        $finish;
    end

endmodule
