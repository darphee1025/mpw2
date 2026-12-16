# Shift-only compatibility entry. ATE_CLK and PLL_RESET_N have no OCC
# capture path in this RTL. Do not use this file for at-speed signoff.
source [file join [file dirname [info script]] jwq79803_mpw_dft.sdc]
