
`timescale 1ns/1ps

module tb_spi_shift_register;

    reg clk, rst, load;
    reg tx_shift, rx_sample;
    reg [7:0] tx_data;
    reg miso;
    reg [7:0] rx_pattern;
    integer i;
    wire mosi;
    wire [7:0] rx_data;

    spi_shift_register dut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .tx_shift(tx_shift),
        .rx_sample(rx_sample),
        .tx_data(tx_data),
        .miso(miso),
        .mosi(mosi),
        .rx_data(rx_data)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("sim/shift_register.vcd");
        $dumpvars(0, tb_spi_shift_register);

        rst = 1;
        load = 0;
        tx_shift = 0;
        rx_sample = 0;
        tx_data = 8'b10110010;
        miso = 0;
        rx_pattern = 8'b11001010;

        #20;
        rst = 0;

        // Load transmit data
        #10;
        load = 1;
        #10;
        load = 0;

        // Receive pattern: 11001010
        for (i = 0; i < 8; i = i + 1) begin

    @(negedge clk);
    miso = rx_pattern[7-i];
    rx_sample = 1;

    @(negedge clk);
    rx_sample = 0;

end

        // Shift TX register independently
        repeat (8) begin
            @(negedge clk);
            tx_shift = 1;
            @(negedge clk);
            tx_shift = 0;
        end

        #10;

        $display("TX register = %b", dut.tx_shift_reg);
        $display("RX data = %b", rx_data);
        $display("MOSI = %b", mosi);
        $display("SHIFT REGISTER TEST COMPLETED");


        if (rx_data == rx_pattern)
    $display("PASS: RX data received correctly");
else
    $display("FAIL: RX data mismatch");

$display("Expected RX = %b", rx_pattern);
$display("Actual RX   = %b", rx_data);

        $finish;
    end

endmodule
