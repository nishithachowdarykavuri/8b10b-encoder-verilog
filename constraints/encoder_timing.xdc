# Virtual clock for timing analysis
create_clock -name virtual_clk -period 12.000

# Input delay assumptions
set_input_delay 1.000 -clock virtual_clk [get_ports {data_in[*]}]
set_input_delay 1.000 -clock virtual_clk [get_ports {rd_in}]
set_input_delay 1.000 -clock virtual_clk [get_ports {is_k}]

# Output delay assumptions
set_output_delay 1.000 -clock virtual_clk [get_ports {code_out[*]}]
set_output_delay 1.000 -clock virtual_clk [get_ports {rd_out}]
set_output_delay 1.000 -clock virtual_clk [get_ports {invalid_k}]