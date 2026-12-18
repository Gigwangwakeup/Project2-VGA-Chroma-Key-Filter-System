vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xpm
vlib modelsim_lib/msim/microblaze_v11_0_4
vlib modelsim_lib/msim/xil_defaultlib
vlib modelsim_lib/msim/axi_lite_ipif_v3_0_4
vlib modelsim_lib/msim/lib_pkg_v1_0_2
vlib modelsim_lib/msim/lib_srl_fifo_v1_0_2
vlib modelsim_lib/msim/lib_cdc_v1_0_2
vlib modelsim_lib/msim/axi_uartlite_v2_0_26
vlib modelsim_lib/msim/lmb_v10_v3_0_11
vlib modelsim_lib/msim/lmb_bram_if_cntlr_v4_0_19
vlib modelsim_lib/msim/blk_mem_gen_v8_4_4
vlib modelsim_lib/msim/generic_baseblocks_v2_1_0
vlib modelsim_lib/msim/axi_infrastructure_v1_1_0
vlib modelsim_lib/msim/axi_register_slice_v2_1_22
vlib modelsim_lib/msim/fifo_generator_v13_2_5
vlib modelsim_lib/msim/axi_data_fifo_v2_1_21
vlib modelsim_lib/msim/axi_crossbar_v2_1_23
vlib modelsim_lib/msim/axi_intc_v4_1_15
vlib modelsim_lib/msim/xlconcat_v2_1_4
vlib modelsim_lib/msim/mdm_v3_2_19
vlib modelsim_lib/msim/proc_sys_reset_v5_0_13

vmap xpm modelsim_lib/msim/xpm
vmap microblaze_v11_0_4 modelsim_lib/msim/microblaze_v11_0_4
vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib
vmap axi_lite_ipif_v3_0_4 modelsim_lib/msim/axi_lite_ipif_v3_0_4
vmap lib_pkg_v1_0_2 modelsim_lib/msim/lib_pkg_v1_0_2
vmap lib_srl_fifo_v1_0_2 modelsim_lib/msim/lib_srl_fifo_v1_0_2
vmap lib_cdc_v1_0_2 modelsim_lib/msim/lib_cdc_v1_0_2
vmap axi_uartlite_v2_0_26 modelsim_lib/msim/axi_uartlite_v2_0_26
vmap lmb_v10_v3_0_11 modelsim_lib/msim/lmb_v10_v3_0_11
vmap lmb_bram_if_cntlr_v4_0_19 modelsim_lib/msim/lmb_bram_if_cntlr_v4_0_19
vmap blk_mem_gen_v8_4_4 modelsim_lib/msim/blk_mem_gen_v8_4_4
vmap generic_baseblocks_v2_1_0 modelsim_lib/msim/generic_baseblocks_v2_1_0
vmap axi_infrastructure_v1_1_0 modelsim_lib/msim/axi_infrastructure_v1_1_0
vmap axi_register_slice_v2_1_22 modelsim_lib/msim/axi_register_slice_v2_1_22
vmap fifo_generator_v13_2_5 modelsim_lib/msim/fifo_generator_v13_2_5
vmap axi_data_fifo_v2_1_21 modelsim_lib/msim/axi_data_fifo_v2_1_21
vmap axi_crossbar_v2_1_23 modelsim_lib/msim/axi_crossbar_v2_1_23
vmap axi_intc_v4_1_15 modelsim_lib/msim/axi_intc_v4_1_15
vmap xlconcat_v2_1_4 modelsim_lib/msim/xlconcat_v2_1_4
vmap mdm_v3_2_19 modelsim_lib/msim/mdm_v3_2_19
vmap proc_sys_reset_v5_0_13 modelsim_lib/msim/proc_sys_reset_v5_0_13

vlog -work xpm  -incr -sv "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
"C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \

vcom -work xpm  -93 \
"C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_VCOMP.vhd" \

vcom -work microblaze_v11_0_4  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/9285/hdl/microblaze_v11_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_0/sim/VGA_Chroma_Key_microblaze_0_0.vhd" \

vcom -work axi_lite_ipif_v3_0_4  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/66ea/hdl/axi_lite_ipif_v3_0_vh_rfs.vhd" \

vcom -work lib_pkg_v1_0_2  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/0513/hdl/lib_pkg_v1_0_rfs.vhd" \

vcom -work lib_srl_fifo_v1_0_2  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/51ce/hdl/lib_srl_fifo_v1_0_rfs.vhd" \

vcom -work lib_cdc_v1_0_2  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ef1e/hdl/lib_cdc_v1_0_rfs.vhd" \

vcom -work axi_uartlite_v2_0_26  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/5edb/hdl/axi_uartlite_v2_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_axi_uartlite_0_0/sim/VGA_Chroma_Key_axi_uartlite_0_0.vhd" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_clk_wiz_0/VGA_Chroma_Key_clk_wiz_0_clk_wiz.v" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_clk_wiz_0/VGA_Chroma_Key_clk_wiz_0.v" \

vcom -work lmb_v10_v3_0_11  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/c2ed/hdl/lmb_v10_v3_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_dlmb_v10_0/sim/VGA_Chroma_Key_dlmb_v10_0.vhd" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_ilmb_v10_0/sim/VGA_Chroma_Key_ilmb_v10_0.vhd" \

vcom -work lmb_bram_if_cntlr_v4_0_19  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/0b98/hdl/lmb_bram_if_cntlr_v4_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_dlmb_bram_if_cntlr_0/sim/VGA_Chroma_Key_dlmb_bram_if_cntlr_0.vhd" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_ilmb_bram_if_cntlr_0/sim/VGA_Chroma_Key_ilmb_bram_if_cntlr_0.vhd" \

vlog -work blk_mem_gen_v8_4_4  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/2985/simulation/blk_mem_gen_v8_4.v" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_lmb_bram_0/sim/VGA_Chroma_Key_lmb_bram_0.v" \

vlog -work generic_baseblocks_v2_1_0  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/b752/hdl/generic_baseblocks_v2_1_vl_rfs.v" \

vlog -work axi_infrastructure_v1_1_0  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl/axi_infrastructure_v1_1_vl_rfs.v" \

vlog -work axi_register_slice_v2_1_22  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/af2c/hdl/axi_register_slice_v2_1_vl_rfs.v" \

vlog -work fifo_generator_v13_2_5  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/simulation/fifo_generator_vlog_beh.v" \

vcom -work fifo_generator_v13_2_5  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/hdl/fifo_generator_v13_2_rfs.vhd" \

vlog -work fifo_generator_v13_2_5  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/hdl/fifo_generator_v13_2_rfs.v" \

vlog -work axi_data_fifo_v2_1_21  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/54c0/hdl/axi_data_fifo_v2_1_vl_rfs.v" \

vlog -work axi_crossbar_v2_1_23  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/bc0a/hdl/axi_crossbar_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_xbar_0/sim/VGA_Chroma_Key_xbar_0.v" \

vcom -work axi_intc_v4_1_15  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/47b8/hdl/axi_intc_v4_1_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_axi_intc_0/sim/VGA_Chroma_Key_microblaze_0_axi_intc_0.vhd" \

vlog -work xlconcat_v2_1_4  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/4b67/hdl/xlconcat_v2_1_vl_rfs.v" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_xlconcat_0/sim/VGA_Chroma_Key_microblaze_0_xlconcat_0.v" \

vcom -work mdm_v3_2_19  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/8715/hdl/mdm_v3_2_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_mdm_1_0/sim/VGA_Chroma_Key_mdm_1_0.vhd" \

vcom -work proc_sys_reset_v5_0_13  -93 \
"../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/8842/hdl/proc_sys_reset_v5_0_vh_rfs.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_rst_clk_wiz_100M_0/sim/VGA_Chroma_Key_rst_clk_wiz_100M_0.vhd" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_axi_uartlite_1_0/sim/VGA_Chroma_Key_axi_uartlite_1_0.vhd" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ipshared/cce8/hdl/sccbip_v1_0_S00_AXI.v" \

vlog -work xil_defaultlib  -incr -sv "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ipshared/cce8/src/ov7670_sccb.sv" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ipshared/cce8/hdl/sccbip_v1_0.v" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_sccbip_0_0/sim/VGA_Chroma_Key_sccbip_0_0.v" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/sim/ila_0.v" \
"../../../bd/VGA_Chroma_Key/ipshared/d94e/hdl/VGA_OV7670_v1_0_S00_AXI.v" \

vlog -work xil_defaultlib  -incr -sv "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ipshared/d94e/hdl/VGA_OV7670_top.sv" \

vlog -work xil_defaultlib  -incr "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/d0f7" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl" "+incdir+../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/src/ila_0/hdl/verilog" \
"../../../bd/VGA_Chroma_Key/ipshared/d94e/hdl/VGA_OV7670_v1_0.v" \
"../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/sim/VGA_Chroma_Key_VGA_OV7670_0_0.v" \
"../../../bd/VGA_Chroma_Key/sim/VGA_Chroma_Key.v" \

vlog -work xil_defaultlib \
"glbl.v"

