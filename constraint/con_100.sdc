# This is a sample SDC file for a design running at 100 MHz.
#Can be used as a template for other frequencies by changing the clock period and input/output delays accordingly.
# 100 MHz  -> 10 ns
# 150 MHz  -> 6.667 ns
# 200 MHz  -> 5 ns
# 1 GHz    -> 1 ns
# 2 GHz    -> 0.5 ns
create_clock -name clk -period 10.000 [get_ports clk]
set_clock_uncertainty 0.100 [get_clocks clk]
set_clock_transition 0.050 [get_clocks clk]
set_input_delay 1.000 -clock clk [remove_from_collection [all_inputs] [get_ports {clk rst}]]
set_false_path -from [get_ports rst]
set_output_delay 1.000 -clock clk [all_outputs]
set_load 0.050 [all_outputs]