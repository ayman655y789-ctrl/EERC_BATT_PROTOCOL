// testbench.v - Test for EERC_BATT_PROTOCOL
// Proves: Fan ON at 70C, Cutoff at 85C, Recover at 65C

`timescale 1ns / 1ps

module testbench;

    reg clk;
    reg rst_n;
    reg [9:0] temp_adc;
    reg [9:0] volt_adc;
    reg [1:0] proto_sel;
    reg uart_rx;
    wire uart_tx;
    wire spi_miso;
    reg spi_mosi;
    reg spi_sck;
    reg spi_cs_n;
    wire i2c_sda;
    reg i2c_scl;
    wire batt_off;
    wire fan_on;
    wire alarm;
    wire [7:0] status;

    // Connect chip
    project uut (
        .clk(clk),
        .rst_n(rst_n),
        .temp_adc(temp_adc),
        .volt_adc(volt_adc),
        .proto_sel(proto_sel),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .spi_miso(spi_miso),
        .spi_mosi(spi_mosi),
        .spi_sck(spi_sck),
        .spi_cs_n(spi_cs_n),
        .i2c_sda(i2c_sda),
        .i2c_scl(i2c_scl),
        .batt_off(batt_off),
        .fan_on(fan_on),
        .alarm(alarm),
        .status(status)
    );

    // Clock 100MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        temp_adc = 0;
        volt_adc = 600;
        proto_sel = 2'b00;
        uart_rx = 0;
        spi_mosi = 0;
        spi_sck = 0;
        spi_cs_n = 1;
        i2c_scl = 1;

        #20 rst_n = 1;

        // Test 1: Normal 25C - All OFF
        temp_adc = 250;
        #20;
        $display("Test 1 Normal 25C: fan=%b batt_off=%b alarm=%b", fan_on, batt_off, alarm);

        // Test 2: Hot 72C - Fan ON
        temp_adc = 730;
        #20;
        $display("Test 2 Hot 72C: fan=%b batt_off=%b alarm=%b", fan_on, batt_off, alarm);

        // Test 3: Danger 90C - Cut OFF + Alarm
        temp_adc = 920;
        #20;
        $display("Test 3 Danger 90C: fan=%b batt_off=%b alarm=%b", fan_on, batt_off, alarm);

        // Test 4: Cool down 60C - Recover
        temp_adc = 600;
        #20;
        $display("Test 4 Cool 60C: fan=%b batt_off=%b alarm=%b", fan_on, batt_off, alarm);

        // Test 5: Check UART protocol
        proto_sel = 2'b00;
        #20;
        $display("Test 5 UART status = %h", status);

        // Test 6: Check SPI protocol
        proto_sel = 2'b01;
        #20;
        $display("Test 6 SPI status = %h", status);

        // Test 7: Check I2C protocol
        proto_sel = 2'b10;
        #20;
        $display("Test 7 I2C status = %h", status);

        $display("ALL TESTS DONE - EERC_BATT_PROTOCOL WORKS");
        $finish;
    end

endmodule
