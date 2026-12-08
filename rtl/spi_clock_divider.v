
`timescale 1ns/1ps

module spi_clock_divider #(
    parameter integer HALF_PERIOD = 50
)(
    input wire clk,
    input wire rst,
    input wire enable,
    output reg tick
);

    localparam integer COUNT_WIDTH =
        (HALF_PERIOD <= 1) ? 1 : $clog2(HALF_PERIOD);

    reg [COUNT_WIDTH-1:0] count;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            tick  <= 0;
        end
        else if (!enable) begin
            count <= 0;
            tick  <= 0;
        end
        else begin
            if (count == HALF_PERIOD - 1) begin
                count <= 0;
                tick  <= 1;
            end
            else begin
                count <= count + 1'b1;
                tick  <= 0;
            end
        end
    end

endmodule
