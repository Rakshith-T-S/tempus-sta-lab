# CC0 1.0. Standalone Tempus STA flow for the teaching kit.
# Normally started by ./run_lab.sh, which sets the LAB_* environment variables.
# Uses traditional standalone Tempus commands; verify with 'help <cmd>' on
# your installed release if any command is reported as unknown.

set LAB_ROOT [file normalize [file join [file dirname [info script]] ..]]
proc env_or {name fallback} {
  if {[info exists ::env($name)] && $::env($name) ne ""} { return $::env($name) }
  return $fallback
}
# Optional reports: run, but do not abort the flow if a release lacks the command.
proc optional_report {file args} {
  if {[catch {uplevel #0 [concat $args [list > $file]]} msg]} {
    puts "LAB-WARN: optional report '[lindex $args 0]' failed or unavailable: $msg"
  }
}

set LAB_VARIANT   [env_or LAB_VARIANT baseline]
set LAB_CORNER    [env_or LAB_CORNER slow]
set LAB_PERIOD    [env_or LAB_PERIOD 1.50]
set LAB_SKIP_SPEF [env_or LAB_SKIP_SPEF 0]
set LAB_EXIT      [env_or LAB_EXIT 0]

if {$LAB_VARIANT ni {baseline setup_fixed hold_fixed both_fixed}} {
  error "LAB_VARIANT must be baseline | setup_fixed | hold_fixed | both_fixed"
}
if {$LAB_CORNER ni {slow fast}} { error "LAB_CORNER must be slow | fast" }
if {![string is double -strict $LAB_PERIOD] || $LAB_PERIOD <= 0} {
  error "LAB_PERIOD must be a positive number (ns)"
}

set lib     [file join $LAB_ROOT lib edu_${LAB_CORNER}.lib]
set netlist [file join $LAB_ROOT netlist ${LAB_VARIANT}.v]
set sdc     [file join $LAB_ROOT constraints demo.sdc]
set spef    [file normalize [env_or LAB_SPEF [file join $LAB_ROOT spef ${LAB_VARIANT}.spef]]]
foreach f [list $lib $netlist $sdc $spef] {
  if {![file readable $f]} { error "Missing input file: $f" }
}
set tag [env_or LAB_TAG "${LAB_VARIANT}_${LAB_CORNER}_T${LAB_PERIOD}"]
set R [file join $LAB_ROOT reports $tag]
file mkdir $R

puts "LAB: variant=$LAB_VARIANT corner=$LAB_CORNER period=${LAB_PERIOD}ns spef=[expr {$LAB_SKIP_SPEF ? "none" : $spef}]"
puts "LAB: reports -> $R"

# ---- Step 1: timing library (same corner used for early and late) ----
read_lib -max $lib
read_lib -min $lib
# ---- Step 2: gate-level netlist and top module ----
read_verilog $netlist
set_top_module sta_demo
# ---- Step 3: constraints ----
read_sdc $sdc
# ---- Step 4: parasitics ----
if {!$LAB_SKIP_SPEF} { read_spef $spef }
# ---- Step 5: timing update ----
update_timing

# ---- Step 6: sanity reports (read these first!) ----
optional_report [file join $R check_timing.rpt] check_timing -verbose
optional_report [file join $R annotated_parasitics.rpt] report_annotated_parasitics
optional_report [file join $R clocks.rpt] report_clocks

# ---- Step 7: timing reports ----
report_timing -late  -max_paths 10 > [file join $R setup_top10.rpt]
report_timing -early -max_paths 10 > [file join $R hold_top10.rpt]
report_timing -late  -from [get_pins u_launch/CK] -to [get_pins u_setup/D] \
              -path_type full_clock -net > [file join $R setup_long_path.rpt]
report_timing -early -from [get_pins u_launch/CK] -to [get_pins u_hold/D] \
              -path_type full_clock -net > [file join $R hold_short_path.rpt]
report_timing -late  -from [get_ports din]  > [file join $R input_setup.rpt]
report_timing -early -from [get_ports din]  > [file join $R input_hold.rpt]
report_timing -late  -to [get_ports {dout status}] > [file join $R output_setup.rpt]
report_timing -early -to [get_ports {dout status}] > [file join $R output_hold.rpt]
optional_report [file join $R violators.rpt] report_constraint -all_violators
optional_report [file join $R summary.rpt] report_analysis_summary

puts "LAB: DONE. Open the .rpt files in $R"
if {$LAB_EXIT} { exit }
