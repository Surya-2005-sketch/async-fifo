# ============================================================
# ASYNC FIFO - OpenSTA
# ============================================================

# SKY130 timing library
read_liberty \
/home/surya/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Technology-mapped FIFO
read_verilog synthesis/async_fifo_sky130.v

# Top-level design
link_design async_fifo

# Timing constraints
read_sdc synthesis/async_fifo.sdc

# ------------------------------------------------------------
# Reports
# ------------------------------------------------------------

report_checks -path_delay min_max -fields {slew cap input_pins nets} \
    > synthesis/timing_checks.rpt

report_clock_properties \
    > synthesis/clock_properties.rpt

report_checks -path_delay max -group_count 10 \
    > synthesis/setup_paths.rpt

report_checks -path_delay min -group_count 10 \
    > synthesis/hold_paths.rpt
