# CC0 1.0. OPTIONAL MMMC template for later lessons. Not used by run_lab.sh.
# Check view-definition syntax/loader on your Tempus release before use.
set R [file normalize [file join [file dirname [info script]] ..]]
create_library_set -name LS_SLOW -timing [list [file join $R lib edu_slow.lib]]
create_library_set -name LS_FAST -timing [list [file join $R lib edu_fast.lib]]
create_rc_corner   -name RC_EDU -T 25
create_delay_corner -name DC_SLOW -library_set LS_SLOW -rc_corner RC_EDU
create_delay_corner -name DC_FAST -library_set LS_FAST -rc_corner RC_EDU
create_constraint_mode -name MODE_EDU -sdc_files [list [file join $R constraints demo.sdc]]
create_analysis_view -name VIEW_SETUP -constraint_mode MODE_EDU -delay_corner DC_SLOW
create_analysis_view -name VIEW_HOLD  -constraint_mode MODE_EDU -delay_corner DC_FAST
set_analysis_view -setup {VIEW_SETUP} -hold {VIEW_HOLD}
