
`timescale 1ns/1ps

module spi_master #(
    parameter integer HALF_PERIOD = 50
)(
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] tx_data,
    input wire miso,

    output wire [7:0] rx_data,
    output wire busy,
    output wire done,
    output wire sclk,
    output wire mosi,
    output wire cs_n
);

    wire load;
    wire tick;
    wire tx_shift;
    wire rx_sample;
    wire transfer_done;
    wire [3:0] bit_count;

    // FSM
    spi_fsm fsm_inst (
        .clk(clk),
        .rst(rst),
        .start(start),
        .transfer_done(transfer_done),
        .load(load),
        .busy(busy),
        .done(done),
        .cs_n(cs_n)
    );

    // Clock divider
    spi_clock_divider #(
        .HALF_PERIOD(HALF_PERIOD)
    ) divider_inst (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .tick(tick)
    );

    // SPI Mode 0 timing controller
    spi_mode0_timing timing_inst (
        .clk(clk),
        .rst(rst),
        .enable(busy),
        .tick(tick),
        .sclk(sclk),
        .tx_shift(tx_shift),
        .rx_sample(rx_sample),
        .transfer_done(transfer_done),
        .bit_count(bit_count)
    );

    // Independent TX and RX shift registers
    spi_shift_register shift_inst (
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

endmodule
