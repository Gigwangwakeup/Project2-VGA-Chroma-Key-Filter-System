# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: D:\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\VGA_Chromakey_Filter_System_system\_ide\scripts\systemdebugger_vga_chromakey_filter_system_system_standalone.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source D:\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\VGA_Chromakey_Filter_System_system\_ide\scripts\systemdebugger_vga_chromakey_filter_system_system_standalone.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Basys3 210183BB7C72A" && level==0 && jtag_device_ctx=="jsn-Basys3-210183BB7C72A-0362d093-0"}
fpga -file D:/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/VGA_Chromakey_Filter_System/_ide/bitstream/VGA_Chroma_Key_wrapper.bit
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw D:/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/VGA_Chroma_Key_wrapper/export/VGA_Chroma_Key_wrapper/hw/VGA_Chroma_Key_wrapper.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/VGA_Chromakey_Filter_System/Debug/VGA_Chromakey_Filter_System.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
