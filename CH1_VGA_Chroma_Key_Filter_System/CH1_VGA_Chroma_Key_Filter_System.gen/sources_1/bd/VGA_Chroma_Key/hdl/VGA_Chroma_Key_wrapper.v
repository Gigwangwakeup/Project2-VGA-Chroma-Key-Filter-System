//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Tue Dec 15 11:08:53 2026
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
    o_Hsync,
    o_Vsync,
    o_clk_25,
    o_port_blue,
    o_port_green,
    o_port_red,
    reset,
    sys_clock,
    usb_uart_rxd,
    usb_uart_txd);
  input i_cam_clk;
  input [7:0]i_cam_data;
  input i_cam_href;
  input i_cam_vsync;
  output o_Hsync;
  output o_Vsync;
  output o_clk_25;
  output [3:0]o_port_blue;
  output [3:0]o_port_green;
  output [3:0]o_port_red;
  input reset;
  input sys_clock;
  input usb_uart_rxd;
  output usb_uart_txd;

  wire i_cam_clk;
  wire [7:0]i_cam_data;
  wire i_cam_href;
  wire i_cam_vsync;
  wire o_Hsync;
  wire o_Vsync;
  wire o_clk_25;
  wire [3:0]o_port_blue;
  wire [3:0]o_port_green;
  wire [3:0]o_port_red;
  wire reset;
  wire sys_clock;
  wire usb_uart_rxd;
  wire usb_uart_txd;

  VGA_Chroma_Key VGA_Chroma_Key_i
       (.i_cam_clk(i_cam_clk),
        .i_cam_data(i_cam_data),
        .i_cam_href(i_cam_href),
        .i_cam_vsync(i_cam_vsync),
        .o_Hsync(o_Hsync),
        .o_Vsync(o_Vsync),
        .o_clk_25(o_clk_25),
        .o_port_blue(o_port_blue),
        .o_port_green(o_port_green),
        .o_port_red(o_port_red),
        .reset(reset),
        .sys_clock(sys_clock),
        .usb_uart_rxd(usb_uart_rxd),
        .usb_uart_txd(usb_uart_txd));
endmodule
