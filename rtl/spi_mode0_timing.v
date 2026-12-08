
`timescale 1ns/1ps

module spi_mode0_timing (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire tick,

    output reg sclk,
    output wire tx_shift,
    output wire rx_sample,
    output wire transfer_done,
    output reg [3:0] bit_count
);

    // Rising SCLK edge: sample MISO
    assign rx_sample =
        enable && tick && !sclk && (bit_count < 8);

    // Falling SCLK edge: shift TX data
    assign tx_shift =
        enable && tick && sclk && (bit_count < 8);

    // Finish after the eighth falling edge
    assign transfer_done =
        enable && tick && sclk && (bit_count == 8);

    always @(posedge clk) begin
        if (rst) begin
            sclk      <= 1'b0;
            bit_count <= 4'd0;
        end
        else if (!enable) begin
            sclk      <= 1'b0;
            bit_count <= 4'd0;
        end
        else if (tick) begin
            if (!sclk) begin
                // Rising edge
                sclk <= 1'b1;

                if (bit_count < 8)
                    bit_count <= bit_count + 1'b1;
            end
            else begin
                // Falling edge
                sclk <= 1'b0;
            end
        end
    end

endmodule
