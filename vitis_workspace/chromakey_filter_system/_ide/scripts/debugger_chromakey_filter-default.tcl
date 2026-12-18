# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: D:\github\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\chromakey_filter_system\_ide\scripts\debugger_chromakey_filter-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source D:\github\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\chromakey_filter_system\_ide\scripts\debugger_chromakey_filter-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Basys3 210183B9AD3EA" && level==0 && jtag_device_ctx=="jsn-Basys3-210183B9AD3EA-0362d093-0"}
fpga -file D:/github/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/chromakey_filter/_ide/bitstream/VGA_Chroma_Key_wrapper.bit
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw D:/github/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/VGA_Chroma_Key_wrapper/export/VGA_Chroma_Key_wrapper/hw/VGA_Chroma_Key_wrapper.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/github/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace/chromakey_filter/Release/chromakey_filter.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
