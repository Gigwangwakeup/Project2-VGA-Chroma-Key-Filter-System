
`timescale 1 ns / 1 ps

module VGA_OV7670_v1_0 #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line


    // Parameters of Axi Slave Bus Interface S00_AXI
    parameter integer C_S00_AXI_DATA_WIDTH = 32,
    parameter integer C_S00_AXI_ADDR_WIDTH = 4
) (
    // Users to add ports here
    // input  wire [3:0] i_mode_sw,
    // input  wire       i_chromakey_sw,
    // external port(OV7670)       	
    // output logic       o_clk_25,
    input  wire       i_cam_clk,
    input  wire       i_cam_href,
    input  wire       i_cam_vsync,
    input  wire [7:0] i_cam_data,
    // external port(VGA)
    output wire       o_Hsync,
    output wire       o_Vsync,
    output wire [3:0] o_port_red,
    output wire [3:0] o_port_green,
    output wire [3:0] o_port_blue,

    // User ports ends
    // Do not modify the ports beyond this line


    // Ports of Axi Slave Bus Interface S00_AXI
    input  wire                                  s00_axi_aclk,
    input  wire                                  s00_axi_aresetn,
    input  wire [    C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
    input  wire [                         2 : 0] s00_axi_awprot,
    input  wire                                  s00_axi_awvalid,
    output wire                                  s00_axi_awready,
    input  wire [    C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
    input  wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
    input  wire                                  s00_axi_wvalid,
    output wire                                  s00_axi_wready,
    output wire [                         1 : 0] s00_axi_bresp,
    output wire                                  s00_axi_bvalid,
    input  wire                                  s00_axi_bready,
    input  wire [    C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
    input  wire [                         2 : 0] s00_axi_arprot,
    input  wire                                  s00_axi_arvalid,
    output wire                                  s00_axi_arready,
    output wire [    C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
    output wire [                         1 : 0] s00_axi_rresp,
    output wire                                  s00_axi_rvalid,
    input  wire                                  s00_axi_rready
);
    // my code begin
    wire [11:0] w_rgb_max;
    wire [11:0] w_rgb_min;
    wire [ 1:0] w_chromakey_sel;
    wire [ 2:0] w_filter_sel;
    // my code end

    // Instantiation of Axi Bus Interface S00_AXI
    VGA_OV7670_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) VGA_OV7670_v1_0_S00_AXI_inst (
        // my code begin
        .o_chromakey_sel(w_chromakey_sel),
        .o_filter_sel   (w_filter_sel),
        .o_rgb_max      (w_rgb_max),
        .o_rgb_min      (w_rgb_min),
        // my code end
        .S_AXI_ACLK     (s00_axi_aclk),
        .S_AXI_ARESETN  (s00_axi_aresetn),
        .S_AXI_AWADDR   (s00_axi_awaddr),
        .S_AXI_AWPROT   (s00_axi_awprot),
        .S_AXI_AWVALID  (s00_axi_awvalid),
        .S_AXI_AWREADY  (s00_axi_awready),
        .S_AXI_WDATA    (s00_axi_wdata),
        .S_AXI_WSTRB    (s00_axi_wstrb),
        .S_AXI_WVALID   (s00_axi_wvalid),
        .S_AXI_WREADY   (s00_axi_wready),
        .S_AXI_BRESP    (s00_axi_bresp),
        .S_AXI_BVALID   (s00_axi_bvalid),
        .S_AXI_BREADY   (s00_axi_bready),
        .S_AXI_ARADDR   (s00_axi_araddr),
        .S_AXI_ARPROT   (s00_axi_arprot),
        .S_AXI_ARVALID  (s00_axi_arvalid),
        .S_AXI_ARREADY  (s00_axi_arready),
        .S_AXI_RDATA    (s00_axi_rdata),
        .S_AXI_RRESP    (s00_axi_rresp),
        .S_AXI_RVALID   (s00_axi_rvalid),
        .S_AXI_RREADY   (s00_axi_rready)
    );

    // Add user logic here
    vga_ov7670_top U_VGA_OV7670_TOP (
        // clock, reset
        .i_clk         (s00_axi_aclk),
        .i_rst         (s00_axi_aresetn),
        // sw
        .i_chromakey_sw(w_chromakey_sel),
        .i_mode_sw     (w_filter_sel),
        .i_rgb_max     (w_rgb_max),
        .i_rgb_min     (w_rgb_min),
        // external port(OV7670)
        // output logic       o_clk_25,
        .i_cam_clk     (i_cam_clk),
        .i_cam_href    (i_cam_href),
        .i_cam_vsync   (i_cam_vsync),
        .i_cam_data    (i_cam_data),
        // external port(VGA)
        .o_Hsync       (o_Hsync),
        .o_Vsync       (o_Vsync),
        .o_port_red    (o_port_red),
        .o_port_green  (o_port_green),
        .o_port_blue   (o_port_blue)
    );
    // User logic ends

endmodule
