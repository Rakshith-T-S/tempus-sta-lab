# CC0 1.0. Interactive exploration. Source AFTER run_tempus.tcl in the same
# Tempus session (start with ./run_lab.sh <variant> <corner> --interactive).

get_ports *
get_clocks *
get_cells *
get_pins u_setup/*

# The two teaching paths with clock and net detail
report_timing -late  -from [get_pins u_launch/CK] -to [get_pins u_setup/D] -path_type full_clock -net
report_timing -early -from [get_pins u_launch/CK] -to [get_pins u_hold/D]  -path_type full_clock -net

# Paths through a middle point of the long chain
report_timing -late -through [get_pins u_s3/Y] -max_paths 3

# Skew experiment (NOT a fix): positive capture latency hurts hold
# set_clock_latency 0.08 [get_pins u_hold/CK]
# update_timing
# report_timing -early -to [get_pins u_hold/D] -path_type full_clock
