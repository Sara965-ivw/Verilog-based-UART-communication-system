`timescale 1ns/1ps
// 8N1 transmitter. start is accepted only when busy is low.
module uart_tx #(parameter integer CLK_FREQ=50000000, BAUD=9600)(
    input wire clk, reset, tx_start, input wire [7:0] tx_data,
    output wire tx, output reg tx_busy, tx_done
);
    localparam integer CPB = (CLK_FREQ + BAUD/2)/BAUD;
    localparam integer CW = (CPB > 1) ? $clog2(CPB) : 1;
    reg [CW-1:0] ticks;
    reg [3:0] bit_index;
    reg [9:0] frame;
    assign tx = tx_busy ? frame[bit_index] : 1'b1;
    always @(posedge clk) begin
        if (reset) begin
            ticks <= 0; bit_index <= 0; frame <= 10'h3ff;
            tx_busy <= 0; tx_done <= 0;
        end else begin
            tx_done <= 0;
            if (!tx_busy) begin
                if (tx_start) begin
                    frame <= {1'b1, tx_data, 1'b0};
                    ticks <= 0; bit_index <= 0; tx_busy <= 1;
                end
            end else if (ticks == CPB-1) begin
                ticks <= 0;
                if (bit_index == 9) begin
                    tx_busy <= 0; tx_done <= 1; bit_index <= 0;
                end else bit_index <= bit_index + 1'b1;
            end else ticks <= ticks + 1'b1;
        end
    end
endmodule
