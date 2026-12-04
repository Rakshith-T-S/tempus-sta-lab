# CC0 1.0. Teaching constraints for sta_demo. Units: ns, pF (from Liberty).
# I/O values are fictitious interface requirements for teaching.
if {![info exists LAB_PERIOD]} { set LAB_PERIOD 1.50 }

create_clock -name core_clk -period $LAB_PERIOD [get_ports clk]
set_clock_transition 0.05 [get_clocks core_clk]
set_clock_uncertainty -setup 0.06 [get_clocks core_clk]
set_clock_uncertainty -hold  0.02 [get_clocks core_clk]

# Input din: latest (max) and earliest (min) arrival after the clock edge
set_input_delay  -clock core_clk -max 0.65 [get_ports din]
set_input_delay  -clock core_clk -min 0.30 [get_ports din]
set_input_transition 0.06 [get_ports din]

# Outputs: external setup budget (max) and external hold requirement (min)
set_output_delay -clock core_clk -max  0.65 [get_ports {dout status}]
set_output_delay -clock core_clk -min -0.10 [get_ports {dout status}]
set_load 0.010 [get_ports {dout status}]

# Ideal clock (no set_propagated_clock). No exceptions are needed.
