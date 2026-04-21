## Constraints for xc7a35ticpg236-1L (Artix-7, e.g., Basys 3 board)
## These are placeholder pins. Edit the 'PACKAGE_PIN' values to match your specific board.

# Clock signal
set_property PACKAGE_PIN W5 [get_ports clk]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# Reset Button (Center Button)
set_property PACKAGE_PIN U18 [get_ports rst_btn]						
	set_property IOSTANDARD LVCMOS33 [get_ports rst_btn]

# Start Button (Switch 15)
set_property PACKAGE_PIN R2 [get_ports start_btn]						
	set_property IOSTANDARD LVCMOS33 [get_ports start_btn]

# Player Buttons: p_btn[0] to p_btn[3] (Left, Right, Up, Down buttons)
set_property PACKAGE_PIN W19 [get_ports {p_btn[0]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[0]}]
set_property PACKAGE_PIN T17 [get_ports {p_btn[1]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[1]}]
set_property PACKAGE_PIN T18 [get_ports {p_btn[2]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[2]}]
set_property PACKAGE_PIN U17 [get_ports {p_btn[3]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[3]}]

# LEDs
set_property PACKAGE_PIN U16 [get_ports go_led]					
	set_property IOSTANDARD LVCMOS33 [get_ports go_led]
set_property PACKAGE_PIN P1 [get_ports fault_led]					
	set_property IOSTANDARD LVCMOS33 [get_ports fault_led]

# Winner LEDs (LED 1 to LED 4)
set_property PACKAGE_PIN E19 [get_ports {winner_led[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[0]}]
set_property PACKAGE_PIN U19 [get_ports {winner_led[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[1]}]
set_property PACKAGE_PIN V19 [get_ports {winner_led[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[2]}]
set_property PACKAGE_PIN W18 [get_ports {winner_led[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[3]}]

# 7 segment display - Segments
set_property PACKAGE_PIN W7 [get_ports {seg_out[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[0]}]
set_property PACKAGE_PIN W6 [get_ports {seg_out[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[1]}]
set_property PACKAGE_PIN U8 [get_ports {seg_out[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg_out[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg_out[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[4]}]
set_property PACKAGE_PIN V5 [get_ports {seg_out[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[5]}]
set_property PACKAGE_PIN U7 [get_ports {seg_out[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[6]}]

# 7 segment display - Anodes
set_property PACKAGE_PIN U2 [get_ports {anode_out[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[0]}]
set_property PACKAGE_PIN U4 [get_ports {anode_out[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[1]}]
set_property PACKAGE_PIN V4 [get_ports {anode_out[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[2]}]
set_property PACKAGE_PIN W4 [get_ports {anode_out[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[3]}]

## Configuration options, can be used for all designs
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
