## Basys 3 clock
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Basys 3 center button is active-high; the wrapper inverts it to create rst_n.
set_property PACKAGE_PIN U18 [get_ports btnc]
set_property IOSTANDARD LVCMOS33 [get_ports btnc]

## SW0: traffic request input reconstructed from the report's single switch input.
set_property PACKAGE_PIN V17 [get_ports sw]
set_property IOSTANDARD LVCMOS33 [get_ports sw]

## Highway LEDs from the original board-validation notes:
## U16 -> green, E19 -> yellow, U19 -> red
set_property PACKAGE_PIN U16 [get_ports led_hwy_g]
set_property IOSTANDARD LVCMOS33 [get_ports led_hwy_g]

set_property PACKAGE_PIN E19 [get_ports led_hwy_y]
set_property IOSTANDARD LVCMOS33 [get_ports led_hwy_y]

set_property PACKAGE_PIN U19 [get_ports led_hwy_r]
set_property IOSTANDARD LVCMOS33 [get_ports led_hwy_r]

## Country-road LEDs from the original board-validation notes:
## V19 -> green, W18 -> yellow, U15 -> red
set_property PACKAGE_PIN V19 [get_ports led_cntry_g]
set_property IOSTANDARD LVCMOS33 [get_ports led_cntry_g]

set_property PACKAGE_PIN W18 [get_ports led_cntry_y]
set_property IOSTANDARD LVCMOS33 [get_ports led_cntry_y]

set_property PACKAGE_PIN U15 [get_ports led_cntry_r]
set_property IOSTANDARD LVCMOS33 [get_ports led_cntry_r]

