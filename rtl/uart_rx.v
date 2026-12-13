`timescale 1ns/1ps
// 8N1 receiver: synchronize input, confirm start, sample bit centers.
// Requires at least 16 clock cycles per bit. Invalid stop bits are discarded.
module uart_rx #(parameter integer CLK_FREQ=50000000, BAUD=9600)(
    input wire clk, reset, rx,
    output reg [7:0] rx_data, output reg rx_done, framing_error
);
    localparam integer CPB = (CLK_FREQ + BAUD/2)/BAUD;
    localparam integer CW = (CPB > 1) ? $clog2(CPB) : 1;
    localparam [1:0] IDLE=0, START=1, DATA=2, STOP=3;
    (* ASYNC_REG = "TRUE" *) reg rx_meta, rx_sync;
    reg [1:0] state;
    reg [CW-1:0] ticks;
    reg [2:0] bit_index;
    reg [7:0] shift;
    always @(posedge clk) begin
        if (reset) begin rx_meta <= 1; rx_sync <= 1; end
        else begin rx_meta <= rx; rx_sync <= rx_meta; end
    end
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE; ticks <= 0; bit_index <= 0;
            shift <= 0; rx_data <= 0; rx_done <= 0; framing_error <= 0;
        end else begin
            rx_done <= 0; framing_error <= 0;
            case (state)
                IDLE: if (!rx_sync) begin state <= START; ticks <= 0; end
                START: if (ticks == CPB/2-1) begin
                    ticks <= 0; bit_index <= 0;
                    if (!rx_sync) state <= DATA; else state <= IDLE;
                end else ticks <= ticks + 1'b1;
                DATA: if (ticks == CPB-1) begin
                    ticks <= 0; shift[bit_index] <= rx_sync;
                    if (bit_index == 7) state <= STOP;
                    else bit_index <= bit_index + 1'b1;
                end else ticks <= ticks + 1'b1;
                STOP: if (ticks == CPB-1) begin
                    ticks <= 0; state <= IDLE;
                    if (rx_sync) begin rx_data <= shift; rx_done <= 1; end
                    else framing_error <= 1;
                end else ticks <= ticks + 1'b1;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
