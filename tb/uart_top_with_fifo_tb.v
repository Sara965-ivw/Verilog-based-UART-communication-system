`timescale 1ns/1ps
module uart_top_with_fifo_tb;
    reg clk=0, rst=1, tx_start=0, rd_en=0;
    reg [7:0] tx_data=0;
    wire tx_serial, tx_busy, tx_done, fifo_empty, fifo_full;
    wire fifo_overflow, fifo_underflow, rx_done, framing_error;
    wire [7:0] fifo_dout;
    integer i, received=0, overflows=0;
    localparam integer CPB=5208;
    always #10 clk=~clk;
    uart_top_with_fifo dut(.*);
    always @(posedge clk) if (!rst) begin
        if (rx_done) received=received+1;
        if (fifo_overflow) overflows=overflows+1;
        if (framing_error) $fatal(1,"Unexpected framing error");
    end
    task send;
        input [7:0] value;
        begin
            @(negedge clk); tx_data=value; tx_start=1;
            @(negedge clk); tx_start=0;
            if (tx_busy !== 1'b1 || tx_serial !== 1'b0) $fatal(1,"Start failed");
            wait (tx_done === 1'b1);
            @(negedge clk);
            if (tx_busy !== 0 || tx_serial !== 1) $fatal(1,"Stop/idle failed");
        end
    endtask
    task read_check;
        input [7:0] expected;
        begin
            @(negedge clk); if (fifo_empty !== 0) $fatal(1,"Unexpected empty FIFO");
            rd_en=1;
            @(negedge clk); rd_en=0;
            if (fifo_dout !== expected) $fatal(1,"Expected %h got %h",expected,fifo_dout);
        end
    endtask
    // Independent serial-line check of the first frame (not just loopback).
    task check_frame;
        input [7:0] expected;
        integer b;
        reg [9:0] bits;
        begin
            bits={1'b1,expected,1'b0};
            @(negedge tx_serial);
            #(CPB*10);
            for (b=0;b<10;b=b+1) begin
                if (tx_serial !== bits[b]) $fatal(1,"Serial bit %0d incorrect",b);
                if (b<9) #(CPB*20);
            end
        end
    endtask
    initial begin
        $dumpfile("build/uart.vcd");
        // Limit waveform size to interface signals.
        $dumpvars(1,uart_top_with_fifo_tb);
        repeat(4) @(negedge clk); rst=0;
        if (fifo_empty !== 1 || tx_serial !== 1) $fatal(1,"Reset failed");
        fork send(8'h55); check_frame(8'h55); join
        send(8'hA3);
        read_check(8'h55); read_check(8'hA3);
        if (fifo_empty !== 1 || received != 2) $fatal(1,"Two-byte check failed");
        for(i=0;i<16;i=i+1) send(i[7:0]);
        if (fifo_full !== 1) $fatal(1,"FIFO not full");
        send(8'hFE);
        if (overflows != 1 || fifo_full !== 1) $fatal(1,"Overflow check failed");
        for(i=0;i<16;i=i+1) read_check(i[7:0]);
        if (fifo_empty !== 1 || received != 19) $fatal(1,"Drain failed");
        @(negedge clk); rd_en=1;
        @(negedge clk); rd_en=0;
        if (fifo_underflow !== 1) $fatal(1,"Underflow not signaled");
        send(8'h00); send(8'hFF); read_check(8'h00); read_check(8'hFF);
        if (fifo_empty !== 1 || received != 21) $fatal(1,"Wraparound check failed");
        $display("PASS: UART 8N1, 21 received frames, ordering, overflow, underflow, wraparound");
        $finish;
    end
    initial begin #30000000; $fatal(1,"Timeout"); end
endmodule
