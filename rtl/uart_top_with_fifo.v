`timescale 1ns/1ps
// Internal UART loopback. FIFO stores successfully received bytes, not TX requests.
module uart_top_with_fifo #(
    parameter integer CLK_FREQ=50000000, BAUD=9600, FIFO_DEPTH=16
)(
    input wire clk, rst, tx_start, input wire [7:0] tx_data,
    input wire rd_en,
    output wire tx_serial, tx_busy, tx_done,
    output wire [7:0] fifo_dout,
    output wire fifo_empty, fifo_full, fifo_overflow, fifo_underflow,
    output wire rx_done, framing_error
);
    wire [7:0] rx_data;
    uart_tx #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) tx_inst (
        .clk(clk), .reset(rst), .tx_start(tx_start), .tx_data(tx_data),
        .tx(tx_serial), .tx_busy(tx_busy), .tx_done(tx_done));
    uart_rx #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) rx_inst (
        .clk(clk), .reset(rst), .rx(tx_serial), .rx_data(rx_data),
        .rx_done(rx_done), .framing_error(framing_error));
    simple_fifo #(.DATA_WIDTH(8), .DEPTH(FIFO_DEPTH)) fifo_inst (
        .clk(clk), .reset(rst), .wr_en(rx_done), .rd_en(rd_en),
        .din(rx_data), .dout(fifo_dout), .empty(fifo_empty), .full(fifo_full),
        .overflow(fifo_overflow), .underflow(fifo_underflow));
endmodule
