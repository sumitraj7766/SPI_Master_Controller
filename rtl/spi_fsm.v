
`timescale 1ns/1ps

module spi_fsm (
    input wire clk,
    input wire rst,
    input wire start,
    input wire transfer_done,

    output wire load,
    output wire busy,
    output wire done,
    output wire cs_n
);

    // State encoding
    localparam IDLE     = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam COMPLETE = 2'b10;

    reg [1:0] state;
    reg [1:0] next_state;

    // State register
    always @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE: begin
                if (start)
                    next_state = TRANSFER;
                else
                    next_state = IDLE;
            end

            TRANSFER: begin
                if (transfer_done)
                    next_state = COMPLETE;
                else
                    next_state = TRANSFER;
            end

            COMPLETE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase

    end

    // Output logic
    assign load = (state == IDLE) && start;
    assign busy  = (state == TRANSFER);
    assign done  = (state == COMPLETE);
    assign cs_n  = (state != TRANSFER);

endmodule
