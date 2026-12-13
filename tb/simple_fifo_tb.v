`timescale 1ns/1ps
module simple_fifo_tb;
    reg clk=0, reset=1, wr_en=0, rd_en=0;
    reg [7:0] din=0;
    wire [7:0] dout;
    wire empty, full, overflow, underflow;
    always #5 clk=~clk;
    simple_fifo #(.DEPTH(3)) dut(.*);
    task step;
        input w,r; input [7:0] v;
        begin @(negedge clk); wr_en=w; rd_en=r; din=v; @(posedge clk); #1; end
    endtask
    initial begin
        repeat(2) @(negedge clk); reset=0;
        step(1,1,8'h11);
        if (empty || !underflow || overflow) $fatal(1,"Empty simultaneous operation");
        step(1,0,8'h22); step(1,0,8'h33);
        if (!full) $fatal(1,"Full flag");
        step(1,1,8'h44);
        if (!full || overflow || dout!==8'h11) $fatal(1,"Full simultaneous operation");
        step(1,0,8'h99);
        if (!overflow || !full) $fatal(1,"Overflow");
        step(0,1,0); if (dout!==8'h22) $fatal(1,"Order 22");
        step(0,1,0); if (dout!==8'h33) $fatal(1,"Order 33");
        step(0,1,0); if (dout!==8'h44 || !empty) $fatal(1,"Order 44");
        step(0,1,0); if (!underflow || dout!==8'h44) $fatal(1,"Underflow");
        $display("PASS: FIFO depth 3, simultaneous operations, wraparound, rejected accesses");
        $finish;
    end
    initial begin #10000; $fatal(1,"Timeout"); end
endmodule
