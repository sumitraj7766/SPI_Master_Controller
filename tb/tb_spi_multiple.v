
`timescale 1ns/1ps

module tb_spi_multiple;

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

    reg [7:0] received_mosi;
    reg [7:0] slave_data;

    integer slave_index;
    integer transaction_count;
    integer pass_count;

    // DUT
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

    // 10 ns system clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Capture master data on rising SCLK edge
    always @(posedge sclk) begin
        if (!cs_n)
            received_mosi = {received_mosi[6:0], mosi};
    end

    // Slave sends next bit on falling SCLK edge
    always @(negedge sclk) begin
        if (!cs_n) begin
            if (slave_index < 7) begin
                slave_index = slave_index + 1;
                miso = slave_data[7 - slave_index];
            end
        end
    end

    // Reusable SPI transaction task
    task spi_transaction;

        input [7:0] master_data;
        input [7:0] slave_response;

        begin

            transaction_count = transaction_count + 1;

            // Prepare transaction
            tx_data = master_data;
            slave_data = slave_response;
            received_mosi = 0;
            slave_index = 0;
            miso = slave_response[7];

            // Start transaction
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for completion
            wait (done == 1);
            #1;

            $display("--------------------------------");
            $display("TRANSACTION %0d", transaction_count);
            $display("TX Expected = %b", master_data);
            $display("TX Received = %b", received_mosi);
            $display("RX Expected = %b", slave_response);
            $display("RX Received = %b", rx_data);

            if (received_mosi == master_data &&
                rx_data == slave_response) begin

                $display("PASS: TRANSACTION %0d",
                         transaction_count);

                pass_count = pass_count + 1;

            end
            else begin

                $display("FAIL: TRANSACTION %0d",
                         transaction_count);

            end

            // Wait until controller returns to IDLE
            @(negedge clk);
            wait (busy == 0 && cs_n == 1);

        end

    endtask

    // Main test
    initial begin

        $dumpfile("sim/spi_multiple.vcd");
        $dumpvars(0, tb_spi_multiple);

        rst = 1;
        start = 0;
        tx_data = 0;
        miso = 0;
        slave_data = 0;

        received_mosi = 0;
        slave_index = 0;
        transaction_count = 0;
        pass_count = 0;

        #20;
        rst = 0;

        #10;

        // Transaction 1
        spi_transaction(8'b10110010, 8'b11001010);

        // Transaction 2
        spi_transaction(8'b11110000, 8'b01010101);

        // Transaction 3
        spi_transaction(8'b00001111, 8'b10101010);

        // Final report
        $display("================================");
        $display("MULTIPLE TRANSACTION TEST");
        $display("Total Transactions = %0d",
                 transaction_count);
        $display("Passed Transactions = %0d",
                 pass_count);

        if (pass_count == 3)
            $display("PASS: ALL TRANSACTIONS VERIFIED");
        else
            $display("FAIL: SOME TRANSACTIONS FAILED");

        $display("================================");

        $finish;

    end

    // Timeout
    initial begin
        #5000;
        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule
