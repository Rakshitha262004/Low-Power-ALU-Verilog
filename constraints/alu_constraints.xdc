## Example constraints for Basys3/Nexus-type board
## Adjust pin LOCs to match your actual board's master XDC

## Operand A - 4 switches (lower nibble shown as example, extend for 8-bit)
set_property PACKAGE_PIN V17 [get_ports {A[0]}]
set_property PACKAGE_PIN V16 [get_ports {A[1]}]
set_property PACKAGE_PIN W16 [get_ports {A[2]}]
set_property PACKAGE_PIN W17 [get_ports {A[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {A[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {A[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {A[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {A[3]}]

## Opcode - 4 switches
set_property PACKAGE_PIN V2 [get_ports {opcode[0]}]
set_property PACKAGE_PIN T3 [get_ports {opcode[1]}]
set_property PACKAGE_PIN T2 [get_ports {opcode[2]}]
set_property PACKAGE_PIN R3 [get_ports {opcode[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {opcode[3]}]

## Enable switch
set_property PACKAGE_PIN V3 [get_ports enable]
set_property IOSTANDARD LVCMOS33 [get_ports enable]

## Result - LEDs
set_property PACKAGE_PIN U16 [get_ports {result[0]}]
set_property PACKAGE_PIN E19 [get_ports {result[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {result[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {result[1]}]

## Flags - LEDs
set_property PACKAGE_PIN V19 [get_ports zero_flag]
set_property PACKAGE_PIN W18 [get_ports carry_flag]
set_property IOSTANDARD LVCMOS33 [get_ports zero_flag]
set_property IOSTANDARD LVCMOS33 [get_ports carry_flag]

## NOTE: This is a TEMPLATE. Replace PACKAGE_PIN values with your
## actual board's pin assignments from its official master XDC file.