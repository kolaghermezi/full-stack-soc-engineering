create_clock -name clk -period 10.0 [get_ports clk]

set_input_delay 1.0 -clock clk \
    [get_ports {rst_n in_valid out_ready}]

set_input_delay 1.0 -clock clk \
    [get_ports {in_data[*]}]

set_output_delay 1.0 -clock clk \
    [get_ports {in_ready out_valid}]

set_output_delay 1.0 -clock clk \
    [get_ports {out_data[*]}]

set_load 0.01 \
    [get_ports {in_ready out_valid}]

set_load 0.01 \
    [get_ports {out_data[*]}]
