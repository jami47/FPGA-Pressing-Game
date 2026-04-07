## Constraints for xc7a35ticpg236-1L (Artix-7, e.g., Basys 3 board)
## These are placeholder pins. Edit the 'PACKAGE_PIN' values to match your specific board.

# Clock signal
set_property PACKAGE_PIN <CLK_PIN> [get_ports clk]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# Reset Button
set_property PACKAGE_PIN <RST_PIN> [get_ports rst_btn]						
	set_property IOSTANDARD LVCMOS33 [get_ports rst_btn]

# Start Button
set_property PACKAGE_PIN <START_PIN> [get_ports start_btn]						
	set_property IOSTANDARD LVCMOS33 [get_ports start_btn]

# Player Buttons: p_btn[0] to p_btn[3] 
set_property PACKAGE_PIN <P1_PIN> [get_ports {p_btn[0]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[0]}]
set_property PACKAGE_PIN <P2_PIN> [get_ports {p_btn[1]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[1]}]
set_property PACKAGE_PIN <P3_PIN> [get_ports {p_btn[2]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[2]}]
set_property PACKAGE_PIN <P4_PIN> [get_ports {p_btn[3]}]						
	set_property IOSTANDARD LVCMOS33 [get_ports {p_btn[3]}]

# LEDs
set_property PACKAGE_PIN <GO_LED_PIN> [get_ports go_led]					
	set_property IOSTANDARD LVCMOS33 [get_ports go_led]
set_property PACKAGE_PIN <FAULT_LED_PIN> [get_ports fault_led]					
	set_property IOSTANDARD LVCMOS33 [get_ports fault_led]

# Winner LEDs
set_property PACKAGE_PIN <W1_LED_PIN> [get_ports {winner_led[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[0]}]
set_property PACKAGE_PIN <W2_LED_PIN> [get_ports {winner_led[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[1]}]
set_property PACKAGE_PIN <W3_LED_PIN> [get_ports {winner_led[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[2]}]
set_property PACKAGE_PIN <W4_LED_PIN> [get_ports {winner_led[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {winner_led[3]}]

# 7 segment display - Segments
set_property PACKAGE_PIN <SEG_A_PIN> [get_ports {seg_out[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[0]}]
set_property PACKAGE_PIN <SEG_B_PIN> [get_ports {seg_out[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[1]}]
set_property PACKAGE_PIN <SEG_C_PIN> [get_ports {seg_out[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[2]}]
set_property PACKAGE_PIN <SEG_D_PIN> [get_ports {seg_out[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[3]}]
set_property PACKAGE_PIN <SEG_E_PIN> [get_ports {seg_out[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[4]}]
set_property PACKAGE_PIN <SEG_F_PIN> [get_ports {seg_out[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[5]}]
set_property PACKAGE_PIN <SEG_G_PIN> [get_ports {seg_out[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {seg_out[6]}]

# 7 segment display - Anodes
set_property PACKAGE_PIN <AN0_PIN> [get_ports {anode_out[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[0]}]
set_property PACKAGE_PIN <AN1_PIN> [get_ports {anode_out[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[1]}]
set_property PACKAGE_PIN <AN2_PIN> [get_ports {anode_out[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[2]}]
set_property PACKAGE_PIN <AN3_PIN> [get_ports {anode_out[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anode_out[3]}]

## Configuration options, can be used for all designs
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
