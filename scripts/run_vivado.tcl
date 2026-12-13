# Run with Vivado/XSim executables on PATH.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
file mkdir build
foreach test {uart_top_with_fifo_tb simple_fifo_tb uart_rx_tb} {
    exec xvlog -sv {*}[glob [file join $root rtl *.v]] [file join $root tb $test.v] >@ stdout 2>@ stderr
    exec xelab $test -s $test >@ stdout 2>@ stderr
    exec xsim $test -runall >@ stdout 2>@ stderr
}
