
`timescale 1ns/1ps

module spi_shift_register (
    input wire clk,
    input wire rst,
    input wire load,
    input wire tx_shift,
    input wire rx_sample,
    input wire [7:0] tx_data,
    input wire miso,

    output wire mosi,
    output wire [7:0] rx_data
);

    reg [7:0] tx_shift_reg;
    reg [7:0] rx_shift_reg;

    // MSB-first transmission
    assign mosi = tx_shift_reg[7];

    // Received data
    assign rx_data = rx_shift_reg;

    always @(posedge clk) begin
        if (rst) begin
            tx_shift_reg <= 8'b0;
            rx_shift_reg <= 8'b0;
        end
        else if (load) begin
            tx_shift_reg <= tx_data;
            rx_shift_reg <= 8'b0;
        end
        else begin
            if (tx_shift)
                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};

            if (rx_sample)
                rx_shift_reg <= {rx_shift_reg[6:0], miso};
        end
    end

endmodule
