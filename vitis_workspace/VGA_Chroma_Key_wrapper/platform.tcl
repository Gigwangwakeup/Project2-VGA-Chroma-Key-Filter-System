# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct D:\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\VGA_Chroma_Key_wrapper\platform.tcl
# 
# OR launch xsct and run below command.
# source D:\Project2-VGA-Chroma-Key-Filter-System\vitis_workspace\VGA_Chroma_Key_wrapper\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {VGA_Chroma_Key_wrapper}\
-hw {D:\Project2-VGA-Chroma-Key-Filter-System\VGA_Chroma_Key_wrapper.xsa}\
-fsbl-target {psu_cortexa53_0} -out {D:/Project2-VGA-Chroma-Key-Filter-System/vitis_workspace}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {empty_application}
platform generate -domains 
platform active {VGA_Chroma_Key_wrapper}
platform generate -quick
platform generate
