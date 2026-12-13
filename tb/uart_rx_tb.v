`timescale 1ns/1ps
module uart_rx_tb;
    reg clk=0, reset=1, rx=1;
    wire [7:0] rx_data;
    wire rx_done, framing_error;
    integer good=0, bad=0, i;
    localparam integer CPB=5208, BIT_NS=CPB*20;
    always #10 clk=~clk;
    uart_rx dut(.*);
    always @(posedge clk) if (!reset) begin
        if (rx_done) good=good+1;
        if (framing_error) bad=bad+1;
    end
    task frame;
        input [7:0] data; input stop_bit;
        integer b;
        begin
            rx=0; #(BIT_NS);
            for (b=0;b<8;b=b+1) begin rx=data[b]; #(BIT_NS); end
            rx=stop_bit; #(BIT_NS*  6/10); rx=1; #(BIT_NS*2);
        end
    endtask
    initial begin
        repeat(4) @(negedge clk); reset=0;
        #7; rx=0; #(BIT_NS/4); rx=1; #(BIT_NS*2);
        if (good!=0 || bad!=0) $fatal(1,"False start accepted");
        frame(8'h96,1);
        if (good!=1 || bad!=0 || rx_data!==8'h96) $fatal(1,"Valid frame failed");
        frame(8'h12,0);
        if (good!=1 || bad!=1 || rx_data!==8'h96) $fatal(1,"Bad stop accepted");
        frame(8'hA5,1);
        if (good!=2 || bad!=1 || rx_data!==8'hA5) $fatal(1,"Recovery failed");
        $display("PASS: RX false-start rejection, invalid stop, valid frames, recovery");
        $finish;
    end
    initial begin #5000000; $fatal(1,"Timeout"); end
endmodule
