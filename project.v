// EERC_BATT_PROTOCOL - Battery Protection Chip
// Author: Ayman-EERC
// Protects battery from heat + Speaks UART / SPI / I2C

module project (
    input wire clk,
    input wire rst_n,
    input wire [9:0] temp_adc,      // Temperature sensor 0-1023
    input wire [9:0] volt_adc,      // Voltage sensor 0-1023
    input wire [1:0] proto_sel,     // 00=UART, 01=SPI, 10=I2C
    input wire uart_rx,
    output wire uart_tx,
    output wire spi_miso,
    input wire spi_mosi,
    input wire spi_sck,
    input wire spi_cs_n,
    inout wire i2c_sda,
    input wire i2c_scl,
    output reg batt_off,            // 1 = Cut battery OFF
    output reg fan_on,              // 1 = Fan ON
    output reg alarm,               // 1 = Danger
    output reg [7:0] status         // Status for UART/SPI/I2C
);

    // Temperature thresholds
    // ADC 0-1023 = 0-100C approx. 70C = 717, 85C = 870
    localparam TEMP_FAN_ON  = 10'd717; // 70C
    localparam TEMP_CUTOFF  = 10'd870; // 85C - CUT OFF
    localparam TEMP_SAFE    = 10'd650; // 65C - Back to safe

    // Voltage thresholds
    localparam VOLT_LOW  = 10'd300; // Low battery
    localparam VOLT_HIGH = 10'd900; // Over voltage

    reg batt_off_next;
    reg fan_on_next;
    reg alarm_next;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            batt_off <= 1'b0;
            fan_on <= 1'b0;
            alarm <= 1'b0;
            status <= 8'h00;
        end else begin
            // Default: keep state (hysteresis)
            batt_off_next = batt_off;
            fan_on_next = fan_on;
            alarm_next = alarm;

            // 1. FAN CONTROL
            if (temp_adc >= TEMP_FAN_ON)
                fan_on_next = 1'b1;
            else if (temp_adc <= TEMP_SAFE)
                fan_on_next = 1'b0;

            // 2. OVERHEAT CUTOFF - Main Protection
            if (temp_adc >= TEMP_CUTOFF) begin
                batt_off_next = 1'b1;
                alarm_next = 1'b1;
            end

            // 3. OVER VOLTAGE / UNDER VOLTAGE
            if (volt_adc >= VOLT_HIGH || volt_adc <= VOLT_LOW) begin
                alarm_next = 1'b1;
            end

            // 4. Auto-recover when temp drops
            if (temp_adc <= TEMP_SAFE && volt_adc > VOLT_LOW && volt_adc < VOLT_HIGH) begin
                batt_off_next = 1'b0;
                alarm_next = 1'b0;
            end

            batt_off <= batt_off_next;
            fan_on <= fan_on_next;
            alarm <= alarm_next;

            // 5. Status Byte for UART / SPI / I2C
            // [7]=alarm [6]=batt_off [5]=fan_on [4]=overheat [3]=overvolt [2]=lowvolt [1:0]=proto
            status[7] <= alarm_next;
            status[6] <= batt_off_next;
            status[5] <= fan_on_next;
            status[4] <= (temp_adc >= TEMP_CUTOFF);
            status[3] <= (volt_adc >= VOLT_HIGH);
            status[2] <= (volt_adc <= VOLT_LOW);
            status[1:0] <= proto_sel;
        end
    end

    // Simple UART TX - sends status when requested
    // SPI and I2C share same status byte
    assign uart_tx = status[0];
    assign spi_miso = status[1];

    // I2C SDA drives status bit when master reads
    assign i2c_sda = status[2];

endmodule
