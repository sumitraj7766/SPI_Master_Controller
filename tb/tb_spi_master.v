
`timescale 1ns/1ps

module tb_spi_master;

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

    reg [7:0] slave_data;
    reg [7:0] received_mosi;

    integer slave_index;

    // SPI Master DUT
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

    // Capture MOSI on every rising SCLK edge
    always @(posedge sclk) begin
        if (!cs_n)
            received_mosi = {received_mosi[6:0], mosi};
    end

    // SPI slave model:
    // Prepare the next MISO bit on falling SCLK edges
    always @(negedge sclk) begin
        if (!cs_n) begin
            if (slave_index < 7) begin
                slave_index = slave_index + 1;
                miso = slave_data[7 - slave_index];
            end
        end
    end

    // Main test sequence
    initial begin

        $dumpfile("sim/spi_master.vcd");
        $dumpvars(0, tb_spi_master);

        rst = 1;
        start = 0;

        tx_data = 8'b10110010;
        slave_data = 8'b11001010;

        received_mosi = 0;
        slave_index = 0;
        miso = 0;

        #20;
        rst = 0;

        #10;
        // Prepare first slave bit before transfer
        miso = slave_data[7];
        start = 1;

        #10;
        start = 0;

        // Wait for transfer completion
        wait (done == 1);
        #10;

        $display("--------------------------------");
        $display("SPI MASTER TEST RESULTS");
        $display("--------------------------------");

        $display("TX expected = %b", tx_data);
        $display("TX received = %b", received_mosi);

        $display("RX expected = %b", slave_data);
        $display("RX received = %b", rx_data);

        $display("BUSY = %b", busy);
        $display("DONE = %b", done);
        $display("CS_N = %b", cs_n);

        $display("--------------------------------");

        if (received_mosi == tx_data)
            $display("PASS: TX DATA MATCH");
        else
            $display("FAIL: TX DATA MISMATCH");

        if (rx_data == slave_data)
            $display("PASS: RX DATA MATCH");
        else
            $display("FAIL: RX DATA MISMATCH");

        if (busy == 0 && cs_n == 1)
            $display("PASS: SPI MASTER IDLE AFTER TRANSFER");
        else
            $display("FAIL: SPI MASTER NOT IDLE");

        $display("--------------------------------");

        $finish;
    end

    // Simulation timeout
    initial begin
        #2000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
