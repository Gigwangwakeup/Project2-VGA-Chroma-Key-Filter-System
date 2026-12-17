-makelib xcelium_lib/xpm -sv \
  "C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
  "C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \
-endlib
-makelib xcelium_lib/xpm \
  "C:/Xilinx/Vivado/2020.2/data/ip/xpm/xpm_VCOMP.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ipshared/03bb/hdl/VGA_OV7670_v1_0_S00_AXI.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib -sv \
  "../../../bd/VGA_Chroma_Key/ipshared/03bb/hdl/VGA_OV7670_top.sv" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ipshared/03bb/hdl/VGA_OV7670_v1_0.v" \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_VGA_OV7670_0_0/sim/VGA_Chroma_Key_VGA_OV7670_0_0.v" \
-endlib
-makelib xcelium_lib/microblaze_v11_0_4 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/9285/hdl/microblaze_v11_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_0/sim/VGA_Chroma_Key_microblaze_0_0.vhd" \
-endlib
-makelib xcelium_lib/axi_lite_ipif_v3_0_4 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/66ea/hdl/axi_lite_ipif_v3_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/lib_pkg_v1_0_2 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/0513/hdl/lib_pkg_v1_0_rfs.vhd" \
-endlib
-makelib xcelium_lib/lib_srl_fifo_v1_0_2 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/51ce/hdl/lib_srl_fifo_v1_0_rfs.vhd" \
-endlib
-makelib xcelium_lib/lib_cdc_v1_0_2 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ef1e/hdl/lib_cdc_v1_0_rfs.vhd" \
-endlib
-makelib xcelium_lib/axi_uartlite_v2_0_26 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/5edb/hdl/axi_uartlite_v2_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_axi_uartlite_0_0/sim/VGA_Chroma_Key_axi_uartlite_0_0.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_clk_wiz_0/VGA_Chroma_Key_clk_wiz_0_clk_wiz.v" \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_clk_wiz_0/VGA_Chroma_Key_clk_wiz_0.v" \
-endlib
-makelib xcelium_lib/lmb_v10_v3_0_11 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/c2ed/hdl/lmb_v10_v3_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_dlmb_v10_0/sim/VGA_Chroma_Key_dlmb_v10_0.vhd" \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_ilmb_v10_0/sim/VGA_Chroma_Key_ilmb_v10_0.vhd" \
-endlib
-makelib xcelium_lib/lmb_bram_if_cntlr_v4_0_19 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/0b98/hdl/lmb_bram_if_cntlr_v4_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_dlmb_bram_if_cntlr_0/sim/VGA_Chroma_Key_dlmb_bram_if_cntlr_0.vhd" \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_ilmb_bram_if_cntlr_0/sim/VGA_Chroma_Key_ilmb_bram_if_cntlr_0.vhd" \
-endlib
-makelib xcelium_lib/blk_mem_gen_v8_4_4 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/2985/simulation/blk_mem_gen_v8_4.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_lmb_bram_0/sim/VGA_Chroma_Key_lmb_bram_0.v" \
-endlib
-makelib xcelium_lib/axi_intc_v4_1_15 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/47b8/hdl/axi_intc_v4_1_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_axi_intc_0/sim/VGA_Chroma_Key_microblaze_0_axi_intc_0.vhd" \
-endlib
-makelib xcelium_lib/xlconcat_v2_1_4 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/4b67/hdl/xlconcat_v2_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_microblaze_0_xlconcat_0/sim/VGA_Chroma_Key_microblaze_0_xlconcat_0.v" \
-endlib
-makelib xcelium_lib/mdm_v3_2_19 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/8715/hdl/mdm_v3_2_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_mdm_1_0/sim/VGA_Chroma_Key_mdm_1_0.vhd" \
-endlib
-makelib xcelium_lib/proc_sys_reset_v5_0_13 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/8842/hdl/proc_sys_reset_v5_0_vh_rfs.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_rst_clk_wiz_100M_0/sim/VGA_Chroma_Key_rst_clk_wiz_100M_0.vhd" \
-endlib
-makelib xcelium_lib/generic_baseblocks_v2_1_0 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/b752/hdl/generic_baseblocks_v2_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/axi_infrastructure_v1_1_0 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/ec67/hdl/axi_infrastructure_v1_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/axi_register_slice_v2_1_22 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/af2c/hdl/axi_register_slice_v2_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/fifo_generator_v13_2_5 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/simulation/fifo_generator_vlog_beh.v" \
-endlib
-makelib xcelium_lib/fifo_generator_v13_2_5 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/hdl/fifo_generator_v13_2_rfs.vhd" \
-endlib
-makelib xcelium_lib/fifo_generator_v13_2_5 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/276e/hdl/fifo_generator_v13_2_rfs.v" \
-endlib
-makelib xcelium_lib/axi_data_fifo_v2_1_21 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/54c0/hdl/axi_data_fifo_v2_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/axi_crossbar_v2_1_23 \
  "../../../../CH1_VGA_Chroma_Key_Filter_System.gen/sources_1/bd/VGA_Chroma_Key/ipshared/bc0a/hdl/axi_crossbar_v2_1_vl_rfs.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_xbar_0/sim/VGA_Chroma_Key_xbar_0.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_axi_uartlite_1_0/sim/VGA_Chroma_Key_axi_uartlite_1_0.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ipshared/cce8/hdl/sccbip_v1_0_S00_AXI.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib -sv \
  "../../../bd/VGA_Chroma_Key/ipshared/cce8/src/ov7670_sccb.sv" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../bd/VGA_Chroma_Key/ipshared/cce8/hdl/sccbip_v1_0.v" \
  "../../../bd/VGA_Chroma_Key/ip/VGA_Chroma_Key_sccbip_0_0/sim/VGA_Chroma_Key_sccbip_0_0.v" \
  "../../../bd/VGA_Chroma_Key/sim/VGA_Chroma_Key.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  glbl.v
-endlib

