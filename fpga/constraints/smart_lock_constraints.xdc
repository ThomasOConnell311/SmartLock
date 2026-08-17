## Clock
set_property PACKAGE_PIN W5 [get_ports clk]
    set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset Button - btnC
set_property PACKAGE_PIN U18 [get_ports btnC]
set_property IOSTANDARD LVCMOS33 [get_ports btnC]

## LEDs
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property PACKAGE_PIN U19 [get_ports {led[2]}]
set_property PACKAGE_PIN V19 [get_ports {led[3]}]
set_property PACKAGE_PIN W18 [get_ports {led[4]}]
set_property PACKAGE_PIN U15 [get_ports {led[5]}]
set_property PACKAGE_PIN U14 [get_ports {led[6]}]
set_property PACKAGE_PIN V14 [get_ports {led[7]}]
set_property PACKAGE_PIN V13 [get_ports {led[8]}]
set_property PACKAGE_PIN V3  [get_ports {led[9]}]
set_property PACKAGE_PIN W3  [get_ports {led[10]}]
set_property PACKAGE_PIN U3  [get_ports {led[11]}]
set_property PACKAGE_PIN P3  [get_ports {led[12]}]
set_property PACKAGE_PIN N3  [get_ports {led[13]}]
set_property PACKAGE_PIN P1  [get_ports {led[14]}]
set_property PACKAGE_PIN L1  [get_ports {led[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]

## PMOD assignments
##Pmod Header JA
##Sch name = JA1
#set_property PACKAGE_PIN J1 [get_ports {JA[0]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[0]}]
##Sch name = JA2
#set_property PACKAGE_PIN L2 [get_ports {JA[1]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[1]}]
##Sch name = JA3
#set_property PACKAGE_PIN J2 [get_ports {JA[2]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[2]}]
##Sch name = JA4
#set_property PACKAGE_PIN G2 [get_ports {JA[3]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[3]}]
##Sch name = JA7
#set_property PACKAGE_PIN H1 [get_ports {JA[4]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[4]}]
##Sch name = JA8
#set_property PACKAGE_PIN K2 [get_ports {JA[5]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[5]}]
##Sch name = JA9
#set_property PACKAGE_PIN H2 [get_ports {JA[6]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[6]}]
##Sch name = JA10
#set_property PACKAGE_PIN G3 [get_ports {JA[7]}]					
	#set_property IOSTANDARD LVCMOS33 [get_ports {JA[7]}]

## ESP32 TX -> FPGA RX
set_property PACKAGE_PIN J1 [get_ports uart_rx_from_esp32]
    set_property IOSTANDARD LVCMOS33 [get_ports uart_rx_from_esp32]

## FPGA TX -> ESP32 RX
set_property PACKAGE_PIN L2 [get_ports uart_tx_to_esp32]
    set_property IOSTANDARD LVCMOS33 [get_ports uart_tx_to_esp32]

## Servo PWM output
set_property PACKAGE_PIN J2 [get_ports servo_pwm_out]
    set_property IOSTANDARD LVCMOS33 [get_ports servo_pwm_out]

## Keypad rows
set_property PACKAGE_PIN J3 [get_ports {keypad_rows[0]}]
set_property PACKAGE_PIN L3 [get_ports {keypad_rows[1]}]
set_property PACKAGE_PIN M2 [get_ports {keypad_rows[2]}]
set_property PACKAGE_PIN N2 [get_ports {keypad_rows[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {keypad_rows[*]}]
set_property PULLUP true [get_ports {keypad_rows[*]}]

## Keypad columns
set_property PACKAGE_PIN K3 [get_ports {keypad_cols[0]}]
set_property PACKAGE_PIN M3 [get_ports {keypad_cols[1]}]
set_property PACKAGE_PIN M1 [get_ports {keypad_cols[2]}]
set_property PACKAGE_PIN N1 [get_ports {keypad_cols[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {keypad_cols[*]}]