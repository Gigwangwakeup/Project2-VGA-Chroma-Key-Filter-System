//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Thu Dec 17 14:27:29 2026
//Host        : DESKTOP-7CFQ9ND running 64-bit major release  (build 9200)
//Command     : generate_target VGA_Chroma_Key_wrapper.bd
//Design      : VGA_Chroma_Key_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module VGA_Chroma_Key_wrapper
   (i_cam_clk,
    i_cam_data,
    i_cam_href,
    i_cam_vsync,
    i_chromakey_sw,
    i_mode_sw,
    i_rx,
    io_siod,
    o_Hsync,
    o_Vsync,
    o_clk_25,
    o_port_blue,
    o_port_green,
    o_port_red,
    o_sioc,
    o_tx,
    reset,
    sys_clock,
    usb_uart_0_rxd,
    usb_uart_0_txd);
  input i_cam_clk;
  input [7:0]i_cam_data;
  input i_cam_href;
  input i_cam_vsync;
  input i_chromakey_sw;
  input [3:0]i_mode_sw;
  input i_rx;
  inout io_siod;
  output o_Hsync;
  output o_Vsync;
  output o_clk_25;
  output [3:0]o_port_blue;
  output [3:0]o_port_green;
  output [3:0]o_port_red;
  output o_sioc;
  output o_tx;
  input reset;
  input sys_clock;
  input usb_uart_0_rxd;
  output usb_uart_0_txd;

  wire i_cam_clk;
  wire [7:0]i_cam_data;
  wire i_cam_href;
  wire i_cam_vsync;
  wire i_chromakey_sw;
  wire [3:0]i_mode_sw;
  wire i_rx;
  wire io_siod;
  wire o_Hsync;
  wire o_Vsync;
  wire o_clk_25;
  wire [3:0]o_port_blue;
  wire [3:0]o_port_green;
  wire [3:0]o_port_red;
  wire o_sioc;
  wire o_tx;
  wire reset;
  wire sys_clock;
  wire usb_uart_0_rxd;
  wire usb_uart_0_txd;

  VGA_Chroma_Key VGA_Chroma_Key_i
       (.i_cam_clk(i_cam_clk),
        .i_cam_data(i_cam_data),
        .i_cam_href(i_cam_href),
        .i_cam_vsync(i_cam_vsync),
        .i_chromakey_sw(i_chromakey_sw),
        .i_mode_sw(i_mode_sw),
        .i_rx(i_rx),
        .io_siod(io_siod),
        .o_Hsync(o_Hsync),
        .o_Vsync(o_Vsync),
        .o_clk_25(o_clk_25),
        .o_port_blue(o_port_blue),
        .o_port_green(o_port_green),
        .o_port_red(o_port_red),
        .o_sioc(o_sioc),
        .o_tx(o_tx),
        .reset(reset),
        .sys_clock(sys_clock),
        .usb_uart_0_rxd(usb_uart_0_rxd),
        .usb_uart_0_txd(usb_uart_0_txd));
endmodule
