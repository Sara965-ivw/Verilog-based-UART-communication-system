`timescale 1ns/1ps
// Synchronous FIFO with registered read output; supports arbitrary DEPTH >= 1.
// Empty + simultaneous read/write accepts write only (no bypass).
// Full + simultaneous read/write accepts both; otherwise full writes are dropped.
module simple_fifo #(parameter integer DATA_WIDTH=8, DEPTH=16)(
    input wire clk, reset, wr_en, rd_en,
    input wire [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout,
    output wire empty, full,
    output reg overflow, underflow
);
    localparam integer PW = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam integer CW = $clog2(DEPTH+1);
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [PW-1:0] wp, rp;
    reg [CW-1:0] count;
    assign empty = (count == 0);
    assign full = (count == DEPTH);
    wire pop = rd_en && !empty;
    wire push = wr_en && (!full || pop);
    always @(posedge clk) begin
        if (reset) begin
            wp <= 0; rp <= 0; count <= 0; dout <= 0;
            overflow <= 0; underflow <= 0;
        end else begin
            overflow <= wr_en && !push;
            underflow <= rd_en && !pop;
            if (push) begin
                mem[wp] <= din;
                if (wp == DEPTH-1) wp <= 0; else wp <= wp + 1'b1;
            end
            if (pop) begin
                dout <= mem[rp];
                if (rp == DEPTH-1) rp <= 0; else rp <= rp + 1'b1;
            end
            case ({push,pop})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end
endmodule
