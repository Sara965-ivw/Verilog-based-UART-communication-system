IVERILOG ?= iverilog
VVP ?= vvp
RTL := $(wildcard rtl/*.v)
TESTS := uart_top_with_fifo_tb simple_fifo_tb uart_rx_tb
.PHONY: test clean $(TESTS)
test: $(TESTS)
$(TESTS): %: build/%.vvp
	$(VVP) $<
build/%.vvp: tb/%.v $(RTL)
	mkdir -p build
	$(IVERILOG) -g2012 -Wall -s $* -o $@ $(RTL) $<
clean:
	rm -rf build
