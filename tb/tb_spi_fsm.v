
`timescale 1ns/1ps

module tb_spi_fsm;

    reg clk;
    reg rst;
    reg start;
    reg transfer_done;

    wire load;
    wire busy;
    wire done;
    wire cs_n;

    // Instantiate FSM
    spi_fsm dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .transfer_done(transfer_done),
        .load(load),
        .busy(busy),
        .done(done),
        .cs_n(cs_n)
    );

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin
        $dumpfile("sim/fsm_test.vcd");
        $dumpvars(0, tb_spi_fsm);
    end

    // Monitor
    initial begin
        $monitor(
            "Time=%0t | rst=%b | start=%b | transfer_done=%b | state=%b | load=%b | busy=%b | done=%b | cs_n=%b",
            $time, rst, start, transfer_done,
            dut.state, load, busy, done, cs_n
        );
    end

    // Test sequence
    initial begin

        rst = 1;
        start = 0;
        transfer_done = 0;

        // Reset
        #20;
        rst = 0;

        // Start transaction
        #10;
        start = 1;

        #10;
        start = 0;

        // Simulate completion of 8-bit transfer
        #50;
        transfer_done = 1;

        #10;
        transfer_done = 0;

        // Wait and finish
        #30;

        $display("FSM TEST COMPLETED");
        $finish;

    end

endmodule
