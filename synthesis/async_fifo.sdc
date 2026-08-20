# ============================================================
# ASYNC FIFO - TIMING CONSTRAINTS
# SKY130 / OpenSTA
# ============================================================

# ------------------------------------------------------------
# WRITE CLOCK
# 100 MHz = 10 ns period
# ------------------------------------------------------------

create_clock -name wr_clk \
    -period 10.000 \
    [get_ports wr_clk]

# ------------------------------------------------------------
# READ CLOCK
# 100 MHz = 10 ns period
# ------------------------------------------------------------

create_clock -name rd_clk \
    -period 10.000 \
    [get_ports rd_clk]

# ------------------------------------------------------------
# ASYNCHRONOUS CLOCK DOMAINS
#
# wr_clk and rd_clk are independent clocks.
# ------------------------------------------------------------

set_clock_groups -asynchronous \
    -group [get_clocks wr_clk] \
    -group [get_clocks rd_clk]

# ------------------------------------------------------------
# INPUT DELAYS
# ------------------------------------------------------------

set_input_delay 2.0 \
    -clock wr_clk \
    [get_ports {wr_en wr_data[*]}]

set_input_delay 2.0 \
    -clock rd_clk \
    [get_ports rd_en]

# ------------------------------------------------------------
# OUTPUT DELAYS
# ------------------------------------------------------------

set_output_delay 2.0 \
    -clock rd_clk \
    [get_ports rd_data[*]]

set_output_delay 2.0 \
    -clock wr_clk \
    [get_ports full]

set_output_delay 2.0 \
    -clock rd_clk \
    [get_ports empty]

# ------------------------------------------------------------
# CLOCK UNCERTAINTY
# ------------------------------------------------------------

set_clock_uncertainty 0.20 [get_clocks wr_clk]
set_clock_uncertainty 0.20 [get_clocks rd_clk]
