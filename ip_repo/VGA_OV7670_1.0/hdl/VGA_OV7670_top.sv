`timescale 1ns / 1ps
`define ILA_0

// vga_lenna_top
module vga_ov7670_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic        i_clk,
    input  logic        i_rst,
    // sw
    input  logic [ 1:0] i_chromakey_sw,
    input  logic [ 2:0] i_mode_sw,
    input  logic [11:0] i_rgb_max,
    input  logic [11:0] i_rgb_min,
    // external port(OV7670)
    input  logic        i_cam_clk,
    input  logic        i_cam_href,
    input  logic        i_cam_vsync,
    input  logic [ 7:0] i_cam_data,
    // external port(VGA)
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [ 3:0] o_port_red,
    output logic [ 3:0] o_port_green,
    output logic [ 3:0] o_port_blue
);
    // logic
    logic                       w_rst_n;
    logic                       w_pclk;
    logic [               16:0] w_raddr;
    logic [               15:0] w_rdata;
    logic                       w_de;
    logic [$clog2(COL) - 1 : 0] w_Xpixel;
    logic [$clog2(ROW) - 1 : 0] w_Ypixel;
    logic                       w_we;
    logic [               16:0] w_waddr;
    logic [               15:0] w_wdata;

    // logic(for pipeline)
    logic w_Hsync, w_Vsync;
    logic e_Hsync, e_Vsync;
    logic h_Hsync, h_Vsync;
    logic [11:0] w_rgb;
    logic [11:0] e_rgb;
    logic [11:0] h_rgb;
    logic [11:0] w_rgb_out;

    // Delay coordinates by one stage per clock (d[0] = 1 clock delay ... d[8] = 9 clock delay)
    logic       de_d [0:8];
    logic [9:0] x_d  [0:8];
    logic [9:0] y_d  [0:8];
    logic       w_ck_de;

    always_ff @(posedge i_clk) begin
        de_d[0] <= w_de;
        x_d[0]  <= w_Xpixel;
        y_d[0]  <= w_Ypixel;
        for (int i = 1; i <= 8; i++) begin
            de_d[i] <= de_d[i-1];
            x_d[i]  <= x_d[i-1];
            y_d[i]  <= y_d[i-1];
        end
    end

    // CL(assign)
    assign w_rst_n = !i_rst;
    assign {o_port_red, o_port_green, o_port_blue} = w_rgb_out;

    // vga_filter_top
    vga_filter_top U_VGA_FILTER_TOP (
        .i_clk       (i_clk),
        .i_rst       (w_rst_n),
        .i_filter_sel(i_mode_sw),
        .i_Hsync     (h_Hsync),
        .i_Vsync     (h_Vsync),
        .i_pclk      (w_pclk),
        .i_de        (w_ck_de),
        .i_Xpixel    (x_d[8]),
        .i_Ypixel    (y_d[8]),
        .i_rgb       (h_rgb),
        .o_Hsync     (o_Hsync),
        .o_Vsync     (o_Vsync),
        .o_rgb       (w_rgb_out)
    );

    //chromakey
    chromakey U_CHROMAKEY (
        .i_clk    (i_clk),
        .i_rst    (w_rst_n),
        .i_en     (i_chromakey_sw),
        .i_Hsync  (e_Hsync),
        .i_Vsync  (e_Vsync),
        .i_Xpixel (x_d[5]),
        .i_Ypixel (y_d[5]),
        .i_rgb_max(i_rgb_max),
        .i_rgb_min(i_rgb_min),
        .i_de     (de_d[5]),
        .i_rgb    (e_rgb),              // Camera image
        .o_Hsync  (h_Hsync),
        .o_Vsync  (h_Vsync),
        .o_de     (w_ck_de),
        .o_rgb    (h_rgb)
    );

    // pipeline instantiation
    vga_ov7670_pipeline U_OV7670_PIPELINE (
        // clock, reset
        .i_clk  (i_clk),
        .i_rst  (w_rst_n),
        // port
        .i_Hsync(w_Hsync),
        .i_Vsync(w_Vsync),
        .i_rgb  (w_rgb),
        .o_Hsync(e_Hsync),
        .o_Vsync(e_Vsync),
        .o_rgb  (e_rgb)
    );

    // ov7670_controller
    ov7670_controller U_OV7670_CONTROLLER (
        .i_pclk     (i_cam_clk),
        .i_rst      (w_rst_n),
        .i_cam_href (i_cam_href),
        .i_cam_vsync(i_cam_vsync),
        .i_cam_data (i_cam_data),
        .o_we       (w_we),
        .o_waddr    (w_waddr),
        .o_wdata    (w_wdata)
    );

    // framebuffer
    framebuffer U_FRAMEBUFFER (
        // write side
        .i_wclk (i_cam_clk),
        .i_we   (w_we),
        .i_waddr(w_waddr),
        .i_wdata(w_wdata),
        // read side
        .i_rclk (i_clk),
        .i_re   (1'b1),
        .i_raddr(w_raddr),
        .o_rdata(w_rdata)
    );

    //  framebuffer_reader
    framebuffer_reader U_FRAMEBUFFER_READER (
        .i_clk   (i_clk),
        .i_rst   (w_rst_n),
        .i_de    (w_de),
        .i_Xpixel(w_Xpixel),
        .i_Ypixel(w_Ypixel),
        .o_addr  (w_raddr),
        .i_data  (w_rdata),
        .o_rgb   (w_rgb)
    );

    // vga_decoder instantiation
    vga_ov7670_decoder U_VGA_OV7670_DECODER (
        // clock, reset
        .i_clk   (i_clk),
        .i_rst   (w_rst_n),
        // port
        .o_Hsync (w_Hsync),
        .o_Vsync (w_Vsync),
        .o_pclk  (w_pclk),
        .o_Xpixel(w_Xpixel),
        .o_Ypixel(w_Ypixel),
        .o_de    (w_de)
    );
`ifdef ILA_0
    // ILA
    ila_0 U_ILA_0 (
        .clk(i_clk),  // input wire clk
        .probe0(e_rgb),  // input wire [11:0] probe0
        .probe1(x_d[5]),  // input wire [9:0] probe1
        .probe2(y_d[5])  // input wire [9:0] probe2
    );
`endif
endmodule

// vga_filter_top
module vga_filter_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    input  logic                     i_clk,
    input  logic                     i_rst,
    input  logic [              2:0] i_filter_sel,
    input  logic                     i_Hsync,
    input  logic                     i_Vsync,
    input  logic                     i_pclk,
    input  logic                     i_de,
    input  logic [$clog2(COL) - 1:0] i_Xpixel,
    input  logic [$clog2(ROW) - 1:0] i_Ypixel,
    input  logic [             11:0] i_rgb,
    output logic                     o_Hsync,
    output logic                     o_Vsync,
    output logic [             11:0] o_rgb
);
    wire [11:0] w_pixel_rgb, w_conv_rgb;
    wire w_pixel_Hsync, w_conv_Hsync, w_pixel_Vsync, w_conv_Vsync;
    wire sel;

    assign sel = i_filter_sel < 3'd3;
    assign o_rgb = sel ? w_pixel_rgb : w_conv_rgb;
    assign o_Hsync = sel ? w_pixel_Hsync : w_conv_Hsync;
    assign o_Vsync = sel ? w_pixel_Vsync : w_conv_Vsync;

    // pixel filters
    vga_ov7670_pixel u_pixel_filter (
        .i_clk       (i_clk),
        .i_rst       (i_rst),
        .i_filter_sel(i_filter_sel),
        .i_Hsync     (i_Hsync),
        .i_Vsync     (i_Vsync),
        .i_rgb       (i_rgb),
        .i_de        (i_de),
        .o_Hsync     (w_pixel_Hsync),
        .o_Vsync     (w_pixel_Vsync),
        .o_rgb       (w_pixel_rgb)
    );

    // 3x3_filter
    vga_ov7670_3x3 #(
        .COL(COL),
        .ROW(ROW)
    ) u_conv_filter (
        // clock, reset
        .i_clk       (i_clk),
        .i_rst       (i_rst),
        // port
        .i_Hsync     (i_Hsync),
        .i_Vsync     (i_Vsync),
        .i_pclk      (i_pclk),
        .i_de        (i_de),
        .i_Xpixel    (i_Xpixel),
        .i_Ypixel    (i_Ypixel),
        .i_filter_sel(i_filter_sel),
        .i_rgb       (i_rgb),
        .o_Hsync     (w_conv_Hsync),
        .o_Vsync     (w_conv_Vsync),
        .o_rgb       (w_conv_rgb)
    );

endmodule

// 3x3_filter
module vga_ov7670_3x3 #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                     i_clk,
    input  logic                     i_rst,
    // port
    input  logic                     i_Hsync,
    input  logic                     i_Vsync,
    input  logic                     i_pclk,
    input  logic                     i_de,
    input  logic [$clog2(COL) - 1:0] i_Xpixel,
    input  logic [$clog2(ROW) - 1:0] i_Ypixel,
    input  logic [              2:0] i_filter_sel,
    input  logic [             11:0] i_rgb,
    output logic                     o_Hsync,
    output logic                     o_Vsync,
    output logic [             11:0] o_rgb
);
    // localparam (3x3 filter mode)
    localparam logic [2:0] MODE_GAUSSIAN = 3'b011;
    localparam logic [2:0] MODE_SHARPEN = 3'b100;
    localparam logic [2:0] MODE_EMBOSS = 3'b101;
    localparam logic [2:0] MODE_MEDIAN = 3'b110;
    localparam logic [2:0] MODE_CARTOON = 3'b111;
    logic [11:0] w_cartoon_rgb;

    // logic
    logic r_Hsync_d1, r_Vsync_d1, r_de_d1;
    logic r_Hsync_d2, r_Vsync_d2;  // for sta
    logic r_de_d2;
    logic r_de_d3;  // for sta
    logic [11:0] r_rgb_d1, r_rgb_d2;
    logic [11:0] r_rgb_d3;  // for sta
    logic [11:0] w_nonlinear_rgb;
    logic [11:0] w_conv_rgb;

    //-------------------
    // linebuffer 2line (RGB 12bit)
    //-------------------dk
    logic [11:0] r_line1              [0:639];
    logic [11:0] r_line2              [0:639];

    // SL
    always_ff @(posedge i_clk) begin
        if (i_pclk && i_de) begin
            r_line1[i_Xpixel] <= i_rgb;
            r_line2[i_Xpixel] <= r_line1[i_Xpixel];
        end
    end


    //-------------------
    // 3x3 window
    // pixel value (RGB 12bit)
    //-------------------
    logic [11:0] r_p00, r_p01, r_p02;
    logic [11:0] r_p10, r_p11, r_p12;
    logic [11:0] r_p20, r_p21, r_p22;
    logic r_win_valid;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_p00 <= 12'h000;
            r_p01 <= 12'h000;
            r_p02 <= 12'h000;
            r_p10 <= 12'h000;
            r_p11 <= 12'h000;
            r_p12 <= 12'h000;
            r_p20 <= 12'h000;
            r_p21 <= 12'h000;
            r_p22 <= 12'h000;
            r_win_valid <= 1'b0;
        end else begin
            if (i_pclk && i_de) begin
                r_p00 <= r_p01;
                r_p01 <= r_p02;
                r_p02 <= r_line2[i_Xpixel];
                r_p10 <= r_p11;
                r_p11 <= r_p12;
                r_p12 <= r_line1[i_Xpixel];
                r_p20 <= r_p21;
                r_p21 <= r_p22;
                r_p22 <= i_rgb;
                r_win_valid <= (i_Xpixel >= 2) && (i_Ypixel >= 2);
            end
        end
    end


    //-------------------
    // non-linear (median - 2 cycle delay)
    //-------------------
    vga_ov7670_median U_VGA_FILTER_MEDIAN (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_win_valid(r_win_valid),
        .i_p00      (r_p00),
        .i_p01      (r_p01),
        .i_p02      (r_p02),
        .i_p10      (r_p10),
        .i_p11      (r_p11),
        .i_p12      (r_p12),
        .i_p20      (r_p20),
        .i_p21      (r_p21),
        .i_p22      (r_p22),
        .o_rgb      (w_nonlinear_rgb)
    );

    vga_ov7670_cartoon U_VGA_FILTER_CARTOON (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_win_valid(r_win_valid),
        .i_edge_th  (10'd64),        // Example for switch-based adjustment: {sw[15:12], 6'd0}
        .i_p00(r_p00),
        .i_p01(r_p01),
        .i_p02(r_p02),
        .i_p10(r_p10),
        .i_p11(r_p11),
        .i_p12(r_p12),
        .i_p20(r_p20),
        .i_p21(r_p21),
        .i_p22(r_p22),
        .o_rgb(w_cartoon_rgb)
    );

    //-------------------
    // conv. (gaussian / sharpen / color emboss - 2 cycle delay)
    //-------------------
    vga_ov7670_conv U_VGA_FILTER_CONV (
        .i_clk       (i_clk),
        .i_rst       (i_rst),
        .i_filter_sel(i_filter_sel),
        .i_win_valid (r_win_valid),
        .i_p00       (r_p00),
        .i_p01       (r_p01),
        .i_p02       (r_p02),
        .i_p10       (r_p10),
        .i_p11       (r_p11),
        .i_p12       (r_p12),
        .i_p20       (r_p20),
        .i_p21       (r_p21),
        .i_p22       (r_p22),
        .o_rgb       (w_conv_rgb)
    );

    //-------------------
    // output (3 cycle sync delay: 1 cycle window + 2 cycle filter)
    //-------------------
    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_Hsync_d1 <= 1'b1;
            r_Vsync_d1 <= 1'b1;
            r_Hsync_d2 <= 1'b1;   // for sta
            r_Vsync_d2 <= 1'b1;   // for sta
            o_Hsync    <= 1'b1;
            o_Vsync    <= 1'b1;
            r_de_d1    <= 1'b0;
            r_de_d2    <= 1'b0;
            r_de_d3    <= 1'b0;   // for sta
            r_rgb_d1   <= 12'h000;
            r_rgb_d2   <= 12'h000;
            r_rgb_d3   <= 12'h000; // for sta
        end else begin
            // 1 cycle delay (aligned with 3x3 window)
            r_Hsync_d1 <= i_Hsync;
            r_Vsync_d1 <= i_Vsync;
            r_de_d1    <= i_de;
            r_rgb_d1   <= i_rgb;
            // 2 cycle delay (for sta: aligned with filter pipeline stage 1)
            r_Hsync_d2 <= r_Hsync_d1; // for sta
            r_Vsync_d2 <= r_Vsync_d1; // for sta
            r_de_d2    <= r_de_d1;
            r_rgb_d2   <= r_rgb_d1;
            // 3 cycle delay (for sta: aligned with conv / non-linear output)
            o_Hsync    <= r_Hsync_d2; // for sta
            o_Vsync    <= r_Vsync_d2; // for sta
            r_de_d3    <= r_de_d2;    // for sta
            r_rgb_d3   <= r_rgb_d2;   // for sta
        end
    end

    // CL (3x3 output mux)
    always_comb begin
        if (!r_de_d3) begin
            o_rgb = 12'h000;
        end else begin
            case (i_filter_sel)
                MODE_GAUSSIAN, MODE_SHARPEN, MODE_EMBOSS: o_rgb = w_conv_rgb;
                MODE_MEDIAN: o_rgb = w_nonlinear_rgb;
                MODE_CARTOON: o_rgb = w_cartoon_rgb;
                default: o_rgb = r_rgb_d3;
            endcase
        end
    end
endmodule

// 3x3_conv_filter (gaussian / sharpen / color emboss)
module vga_ov7670_conv (
    // clock, reset
    input  logic        i_clk,
    input  logic        i_rst,
    // control signal
    input  logic [ 2:0] i_filter_sel,
    input  logic        i_win_valid,
    // 3x3 window (RGB444)
    input  logic [11:0] i_p00,
    input  logic [11:0] i_p01,
    input  logic [11:0] i_p02,
    input  logic [11:0] i_p10,
    input  logic [11:0] i_p11,
    input  logic [11:0] i_p12,
    input  logic [11:0] i_p20,
    input  logic [11:0] i_p21,
    input  logic [11:0] i_p22,
    // output (2 cycle delay)
    output logic [11:0] o_rgb
);
    // localparam (filter mode)
    localparam logic [2:0] MODE_GAUSSIAN = 3'b011;
    localparam logic [2:0] MODE_SHARPEN = 3'b100;
    localparam logic [2:0] MODE_EMBOSS = 3'b101;

    // localparam (fixed 3x3 kernel coefficients)
    // Gaussian Blur (1/16)
    //   1  2  1
    //   2  4  2
    //   1  2  1
    localparam logic signed [3:0] G_K00 = 4'sd1, G_K01 = 4'sd2, G_K02 = 4'sd1;
    localparam logic signed [3:0] G_K10 = 4'sd2, G_K11 = 4'sd4, G_K12 = 4'sd2;
    localparam logic signed [3:0] G_K20 = 4'sd1, G_K21 = 4'sd2, G_K22 = 4'sd1;

    // Sharpen
    //   0 -1  0
    //  -1  5 -1
    //   0 -1  0
    localparam logic signed [3:0] S_K00 = 4'sd0, S_K01 = -4'sd1, S_K02 = 4'sd0;
    localparam logic signed [3:0] S_K10 = -4'sd1, S_K11 = 4'sd5, S_K12 = -4'sd1;
    localparam logic signed [3:0] S_K20 = 4'sd0, S_K21 = -4'sd1, S_K22 = 4'sd0;

    // Color Embossing
    //  -2 -1  0
    //  -1  1  1
    //   0  1  2
    localparam logic signed [3:0] E_K00 = -4'sd2, E_K01 = -4'sd1, E_K02 = 4'sd0;
    localparam logic signed [3:0] E_K10 = -4'sd1, E_K11 = 4'sd1, E_K12 = 4'sd1;
    localparam logic signed [3:0] E_K20 = 4'sd0, E_K21 = 4'sd1, E_K22 = 4'sd2;


    // logic
    logic signed [3:0] w_k00, w_k01, w_k02;
    logic signed [3:0] w_k10, w_k11, w_k12;
    logic signed [3:0] w_k20, w_k21, w_k22;
    logic w_div16;

    logic [3:0] w_r_out, w_g_out, w_b_out;

    // CL (kernel select)
    always_comb begin
        w_k00   = 4'sd0;
        w_k01   = 4'sd0;
        w_k02   = 4'sd0;
        w_k10   = 4'sd0;
        w_k11   = 4'sd1;
        w_k12   = 4'sd0;
        w_k20   = 4'sd0;
        w_k21   = 4'sd0;
        w_k22   = 4'sd0;
        w_div16 = 1'b0;

        case (i_filter_sel)
            MODE_GAUSSIAN: begin
                w_k00   = G_K00;
                w_k01   = G_K01;
                w_k02   = G_K02;
                w_k10   = G_K10;
                w_k11   = G_K11;
                w_k12   = G_K12;
                w_k20   = G_K20;
                w_k21   = G_K21;
                w_k22   = G_K22;
                w_div16 = 1'b1;
            end
            MODE_SHARPEN: begin
                w_k00   = S_K00;
                w_k01   = S_K01;
                w_k02   = S_K02;
                w_k10   = S_K10;
                w_k11   = S_K11;
                w_k12   = S_K12;
                w_k20   = S_K20;
                w_k21   = S_K21;
                w_k22   = S_K22;
                w_div16 = 1'b0;
            end
            MODE_EMBOSS: begin
                w_k00   = E_K00;
                w_k01   = E_K01;
                w_k02   = E_K02;
                w_k10   = E_K10;
                w_k11   = E_K11;
                w_k12   = E_K12;
                w_k20   = E_K20;
                w_k21   = E_K21;
                w_k22   = E_K22;
                w_div16 = 1'b0;
            end
            default: begin
                w_k11   = 4'sd1;
                w_div16 = 1'b0;
            end
        endcase
    end

    // R channel conv
    conv_3x3_ch U_CONV_R (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[11:8]),
        .i_p01  (i_p01[11:8]),
        .i_p02  (i_p02[11:8]),
        .i_p10  (i_p10[11:8]),
        .i_p11  (i_p11[11:8]),
        .i_p12  (i_p12[11:8]),
        .i_p20  (i_p20[11:8]),
        .i_p21  (i_p21[11:8]),
        .i_p22  (i_p22[11:8]),
        .i_k00  (w_k00),
        .i_k01  (w_k01),
        .i_k02  (w_k02),
        .i_k10  (w_k10),
        .i_k11  (w_k11),
        .i_k12  (w_k12),
        .i_k20  (w_k20),
        .i_k21  (w_k21),
        .i_k22  (w_k22),
        .i_div16(w_div16),
        .o_pixel(w_r_out)
    );

    // G channel conv
    conv_3x3_ch U_CONV_G (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[7:4]),
        .i_p01  (i_p01[7:4]),
        .i_p02  (i_p02[7:4]),
        .i_p10  (i_p10[7:4]),
        .i_p11  (i_p11[7:4]),
        .i_p12  (i_p12[7:4]),
        .i_p20  (i_p20[7:4]),
        .i_p21  (i_p21[7:4]),
        .i_p22  (i_p22[7:4]),
        .i_k00  (w_k00),
        .i_k01  (w_k01),
        .i_k02  (w_k02),
        .i_k10  (w_k10),
        .i_k11  (w_k11),
        .i_k12  (w_k12),
        .i_k20  (w_k20),
        .i_k21  (w_k21),
        .i_k22  (w_k22),
        .i_div16(w_div16),
        .o_pixel(w_g_out)
    );

    // B channel conv
    conv_3x3_ch U_CONV_B (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[3:0]),
        .i_p01  (i_p01[3:0]),
        .i_p02  (i_p02[3:0]),
        .i_p10  (i_p10[3:0]),
        .i_p11  (i_p11[3:0]),
        .i_p12  (i_p12[3:0]),
        .i_p20  (i_p20[3:0]),
        .i_p21  (i_p21[3:0]),
        .i_p22  (i_p22[3:0]),
        .i_k00  (w_k00),
        .i_k01  (w_k01),
        .i_k02  (w_k02),
        .i_k10  (w_k10),
        .i_k11  (w_k11),
        .i_k12  (w_k12),
        .i_k20  (w_k20),
        .i_k21  (w_k21),
        .i_k22  (w_k22),
        .i_div16(w_div16),
        .o_pixel(w_b_out)
    );

    logic        r_win_valid_d1;  // for sta
    logic [11:0] r_p22_d1;  // for sta

    // SL (pipeline align - for sta)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_win_valid_d1 <= 1'b0;  // for sta
            r_p22_d1       <= 12'h000;  // for sta
        end else begin
            r_win_valid_d1 <= i_win_valid;  // for sta
            r_p22_d1       <= i_p22;  // for sta
        end
    end

    // SL (2 cycle delay)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_rgb <= 12'h000;
        end else begin
            if (r_win_valid_d1) o_rgb <= {w_r_out, w_g_out, w_b_out};
            else o_rgb <= r_p22_d1;
        end
    end
endmodule

// single channel (4-bit) 3x3 convolution
module conv_3x3_ch (
    input  logic              i_clk,
    input  logic              i_rst,
    input  logic        [3:0] i_p00,
    input  logic        [3:0] i_p01,
    input  logic        [3:0] i_p02,
    input  logic        [3:0] i_p10,
    input  logic        [3:0] i_p11,
    input  logic        [3:0] i_p12,
    input  logic        [3:0] i_p20,
    input  logic        [3:0] i_p21,
    input  logic        [3:0] i_p22,
    input  logic signed [3:0] i_k00,
    input  logic signed [3:0] i_k01,
    input  logic signed [3:0] i_k02,
    input  logic signed [3:0] i_k10,
    input  logic signed [3:0] i_k11,
    input  logic signed [3:0] i_k12,
    input  logic signed [3:0] i_k20,
    input  logic signed [3:0] i_k21,
    input  logic signed [3:0] i_k22,
    input  logic              i_div16,
    output logic        [3:0] o_pixel
);
    // logic
    logic signed [4:0] w_p00, w_p01, w_p02;
    logic signed [4:0] w_p10, w_p11, w_p12;
    logic signed [4:0] w_p20, w_p21, w_p22;
    logic signed [9:0] w_row0, w_row1, w_row2;
    logic signed [9:0] r_row0, r_row1, r_row2;  // for sta
    logic              r_div16;  // for sta
    logic signed [9:0] w_sum;
    logic signed [9:0] w_scaled;

    // CL (stage 1: row MAC)
    assign w_p00  = {1'b0, i_p00};
    assign w_p01  = {1'b0, i_p01};
    assign w_p02  = {1'b0, i_p02};
    assign w_p10  = {1'b0, i_p10};
    assign w_p11  = {1'b0, i_p11};
    assign w_p12  = {1'b0, i_p12};
    assign w_p20  = {1'b0, i_p20};
    assign w_p21  = {1'b0, i_p21};
    assign w_p22  = {1'b0, i_p22};

    assign w_row0 = (w_p00 * i_k00) + (w_p01 * i_k01) + (w_p02 * i_k02);
    assign w_row1 = (w_p10 * i_k10) + (w_p11 * i_k11) + (w_p12 * i_k12);
    assign w_row2 = (w_p20 * i_k20) + (w_p21 * i_k21) + (w_p22 * i_k22);

    // SL (pipeline register - for sta)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_row0  <= 10'sd0;  // for sta
            r_row1  <= 10'sd0;  // for sta
            r_row2  <= 10'sd0;  // for sta
            r_div16 <= 1'b0;  // for sta
        end else begin
            r_row0  <= w_row0;  // for sta
            r_row1  <= w_row1;  // for sta
            r_row2  <= w_row2;  // for sta
            r_div16 <= i_div16;  // for sta
        end
    end

    // CL (stage 2: sum + scale + saturation)
    assign w_sum    = r_row0 + r_row1 + r_row2;
    assign w_scaled = r_div16 ? (w_sum >>> 4) : w_sum;

    always_comb begin
        if (w_scaled < 10'sd0) o_pixel = 4'd0;
        else if (w_scaled > 10'sd15) o_pixel = 4'd15;
        else o_pixel = w_scaled[3:0];
    end
endmodule

// 3x3 median filter (non-linear)
module vga_ov7670_median (
    input logic i_clk,
    input logic i_rst,
    input logic i_win_valid,
    input logic [11:0] i_p00,
    i_p01,
    i_p02,
    input logic [11:0] i_p10,
    i_p11,
    i_p12,
    input logic [11:0] i_p20,
    i_p21,
    i_p22,
    output logic [11:0] o_rgb
);
    logic [3:0] w_r_out, w_g_out, w_b_out;

    median9_ch U_MED_R (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[11:8]),
        .i_p01  (i_p01[11:8]),
        .i_p02  (i_p02[11:8]),
        .i_p10  (i_p10[11:8]),
        .i_p11  (i_p11[11:8]),
        .i_p12  (i_p12[11:8]),
        .i_p20  (i_p20[11:8]),
        .i_p21  (i_p21[11:8]),
        .i_p22  (i_p22[11:8]),
        .o_pixel(w_r_out)
    );
    median9_ch U_MED_G (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[7:4]),
        .i_p01  (i_p01[7:4]),
        .i_p02  (i_p02[7:4]),
        .i_p10  (i_p10[7:4]),
        .i_p11  (i_p11[7:4]),
        .i_p12  (i_p12[7:4]),
        .i_p20  (i_p20[7:4]),
        .i_p21  (i_p21[7:4]),
        .i_p22  (i_p22[7:4]),
        .o_pixel(w_g_out)
    );
    median9_ch U_MED_B (
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        .i_p00  (i_p00[3:0]),
        .i_p01  (i_p01[3:0]),
        .i_p02  (i_p02[3:0]),
        .i_p10  (i_p10[3:0]),
        .i_p11  (i_p11[3:0]),
        .i_p12  (i_p12[3:0]),
        .i_p20  (i_p20[3:0]),
        .i_p21  (i_p21[3:0]),
        .i_p22  (i_p22[3:0]),
        .o_pixel(w_b_out)
    );

    logic        r_win_valid_d1;  // for sta
    logic [11:0] r_p22_d1;  // for sta

    // SL (pipeline align - for sta)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_win_valid_d1 <= 1'b0;  // for sta
            r_p22_d1       <= 12'h000;  // for sta
        end else begin
            r_win_valid_d1 <= i_win_valid;  // for sta
            r_p22_d1       <= i_p22;  // for sta
        end
    end

    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) o_rgb <= 12'h000;
        else begin
            if (r_win_valid_d1) o_rgb <= {w_r_out, w_g_out, w_b_out};
            else o_rgb <= r_p22_d1;
        end
    end
endmodule


module median9_ch (
    input logic i_clk,
    input logic i_rst,
    input logic [3:0] i_p00,
    i_p01,
    i_p02,
    input logic [3:0] i_p10,
    i_p11,
    i_p12,
    input logic [3:0] i_p20,
    i_p21,
    i_p22,
    output logic [3:0] o_pixel
);
    // step 1 : row sort
    logic [3:0] w_min0, w_mid0, w_max0;
    logic [3:0] w_min1, w_mid1, w_max1;
    logic [3:0] w_min2, w_mid2, w_max2;

    median_sort3 U_ROW0 (
        .i_a  (i_p00),
        .i_b  (i_p01),
        .i_c  (i_p02),
        .o_min(w_min0),
        .o_mid(w_mid0),
        .o_max(w_max0)
    );
    median_sort3 U_ROW1 (
        .i_a  (i_p10),
        .i_b  (i_p11),
        .i_c  (i_p12),
        .o_min(w_min1),
        .o_mid(w_mid1),
        .o_max(w_max1)
    );
    median_sort3 U_ROW2 (
        .i_a  (i_p20),
        .i_b  (i_p21),
        .i_c  (i_p22),
        .o_min(w_min2),
        .o_mid(w_mid2),
        .o_max(w_max2)
    );

    logic [3:0] r_min0, r_mid0, r_max0;  // for sta
    logic [3:0] r_min1, r_mid1, r_max1;  // for sta
    logic [3:0] r_min2, r_mid2, r_max2;  // for sta

    // SL (pipeline register - for sta)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_min0 <= 4'h0;
            r_mid0 <= 4'h0;
            r_max0 <= 4'h0;  // for sta
            r_min1 <= 4'h0;
            r_mid1 <= 4'h0;
            r_max1 <= 4'h0;  // for sta
            r_min2 <= 4'h0;
            r_mid2 <= 4'h0;
            r_max2 <= 4'h0;  // for sta
        end else begin
            r_min0 <= w_min0;
            r_mid0 <= w_mid0;
            r_max0 <= w_max0;  // for sta
            r_min1 <= w_min1;
            r_mid1 <= w_mid1;
            r_max1 <= w_max1;  // for sta
            r_min2 <= w_min2;
            r_mid2 <= w_mid2;
            r_max2 <= w_max2;  // for sta
        end
    end

    // step 2 : column sort

    logic [3:0] w_max_of_min, w_med_of_mid, w_min_of_max;

    median_sort3 U_COL_MIN (
        .i_a  (r_min0),
        .i_b  (r_min1),
        .i_c  (r_min2),
        .o_min(),
        .o_mid(),
        .o_max(w_max_of_min)
    );
    median_sort3 U_COL_MID (
        .i_a  (r_mid0),
        .i_b  (r_mid1),
        .i_c  (r_mid2),
        .o_min(),
        .o_mid(w_med_of_mid),
        .o_max()
    );
    median_sort3 U_COL_MAX (
        .i_a  (r_max0),
        .i_b  (r_max1),
        .i_c  (r_max2),
        .o_min(w_min_of_max),
        .o_mid(),
        .o_max()
    );

    // step 3 : median of 3 candidates
    median_sort3 U_FINAL (
        .i_a  (w_max_of_min),
        .i_b  (w_med_of_mid),
        .i_c  (w_min_of_max),
        .o_min(),
        .o_mid(o_pixel),
        .o_max()
    );

endmodule



module median_sort3 (
    input  logic [3:0] i_a,
    input  logic [3:0] i_b,
    input  logic [3:0] i_c,
    output logic [3:0] o_min,
    output logic [3:0] o_mid,
    output logic [3:0] o_max
);

    logic [3:0] w_s1_min, w_s1_max;
    logic [3:0] w_s2_min, w_s2_max;

    // step 1 : compare a, b
    median_sort2 U_S1 (
        .i_a  (i_a),
        .i_b  (i_b),
        .o_min(w_s1_min),
        .o_max(w_s1_max)
    );

    // step 2 : compare (larger of a, b), c
    median_sort2 U_S2 (
        .i_a  (w_s1_max),
        .i_b  (i_c),
        .o_min(w_s2_min),
        .o_max(w_s2_max)
    );

    // step 3 : compare (smaller of a, b), (smaller of step 2)
    median_sort2 U_S3 (
        .i_a  (w_s1_min),
        .i_b  (w_s2_min),
        .o_min(o_min),
        .o_max(o_mid)
    );


    // CL
    assign o_max = w_s2_max;  // bottom line is fixed after step 2
endmodule

module median_sort2 (
    input  logic [3:0] i_a,
    input  logic [3:0] i_b,
    output logic [3:0] o_min,
    output logic [3:0] o_max
);
    //CL
    assign o_min = (i_a < i_b) ? i_a : i_b;  // smaller one
    assign o_max = (i_a < i_b) ? i_b : i_a;  // larger one
endmodule

// 3x3 cartoon filter (edge line + color quantization)
//  - Same interface and 2-cycle delay as vga_ov7670_conv / vga_ov7670_median
//  - Stage 1: Calculate luminance (Y) for 9 pixels, positive/negative Sobel partial sums, and Gaussian sums per channel (register)
//  - Stage 2: Compare |Gx|+|Gy| with the threshold, quantize blurred values into 4 levels, and output black for edges (o_rgb register)
module vga_ov7670_cartoon (
    // clock, reset
    input logic i_clk,
    input logic i_rst,
    // control signal
    input logic i_win_valid,
    input  logic [ 9:0] i_edge_th,    // Edge threshold (|Gx|+|Gy| range: 0-960), recommended initial value: 64
    // 3x3 window (RGB444)
    input logic [11:0] i_p00,
    input logic [11:0] i_p01,
    input logic [11:0] i_p02,
    input logic [11:0] i_p10,
    input logic [11:0] i_p11,
    input logic [11:0] i_p12,
    input logic [11:0] i_p20,
    input logic [11:0] i_p21,
    input logic [11:0] i_p22,
    // output (2 cycle delay)
    output logic [11:0] o_rgb
);
    //-------------------
    // function
    //-------------------
    // Y ~= (2R + 5G + B) / 8 -> use the undivided range of 0-120
    function automatic logic [6:0] f_luma(input logic [11:0] rgb);
        return ({3'b0, rgb[11:8]} << 1)
             + ({3'b0, rgb[ 7:4]} << 2) + {3'b0, rgb[7:4]}
             +  {3'b0, rgb[ 3:0]};
    endfunction

    // Gaussian 3x3 sum (1 2 1 / 2 4 2 / 1 2 1), maximum 15*16 = 240
    function automatic logic [7:0] f_gauss(input logic [3:0] a00, a01, a02,
                                           input logic [3:0] a10, a11, a12,
                                           input logic [3:0] a20, a21, a22);
        return  {4'b0, a00}       + ({4'b0, a01} << 1) +  {4'b0, a02}
             + ({4'b0, a10} << 1) + ({4'b0, a11} << 2) + ({4'b0, a12} << 1)
             +  {4'b0, a20}       + ({4'b0, a21} << 1) +  {4'b0, a22};
    endfunction

    // Gaussian sum -> blurred value (rounded) -> 4-level quantization (0, 5, 10, 15)
    function automatic logic [3:0] f_quant(input logic [7:0] sum);
        logic [7:0] w_rnd;
        logic [1:0] w_q;
        w_rnd = sum + 8'd8;  // Maximum 248, (sum+8)>>4 = rounded blurred value
        w_q   = w_rnd[7:6];  // Blurred value[3:2]
        return {w_q, 2'b00} + {2'b00, w_q};  // w_q * 5: use the full brightness range
    endfunction

    //-------------------
    // stage 1 (CL)
    //-------------------
    // luma
    logic [6:0] w_y00, w_y01, w_y02;
    logic [6:0] w_y10, w_y11, w_y12;
    logic [6:0] w_y20, w_y21, w_y22;

    assign w_y00 = f_luma(i_p00);
    assign w_y01 = f_luma(i_p01);
    assign w_y02 = f_luma(i_p02);
    assign w_y10 = f_luma(i_p10);
    assign w_y11 = f_luma(i_p11);
    assign w_y12 = f_luma(i_p12);
    assign w_y20 = f_luma(i_p20);
    assign w_y21 = f_luma(i_p21);
    assign w_y22 = f_luma(i_p22);

    // Sobel partial sums (maximum 120*4 = 480 -> 9 bits)
    //  p0x: upper row (line2), p2x: lower row (current input)
    //  px0: left (oldest pixel), px2: right
    logic [8:0] w_gx_r, w_gx_l;  // Gx = right column - left column
    logic [8:0] w_gy_b, w_gy_t;  // Gy = bottom row - top row

    assign w_gx_r = w_y02 + (w_y12 << 1) + w_y22;
    assign w_gx_l = w_y00 + (w_y10 << 1) + w_y20;
    assign w_gy_b = w_y20 + (w_y21 << 1) + w_y22;
    assign w_gy_t = w_y00 + (w_y01 << 1) + w_y02;

    // Gaussian sums per channel
    logic [7:0] w_sum_r, w_sum_g, w_sum_b;

    assign w_sum_r = f_gauss(
        i_p00[11:8],
        i_p01[11:8],
        i_p02[11:8],
        i_p10[11:8],
        i_p11[11:8],
        i_p12[11:8],
        i_p20[11:8],
        i_p21[11:8],
        i_p22[11:8]
    );
    assign w_sum_g = f_gauss(
        i_p00[7:4],
        i_p01[7:4],
        i_p02[7:4],
        i_p10[7:4],
        i_p11[7:4],
        i_p12[7:4],
        i_p20[7:4],
        i_p21[7:4],
        i_p22[7:4]
    );
    assign w_sum_b = f_gauss(
        i_p00[3:0],
        i_p01[3:0],
        i_p02[3:0],
        i_p10[3:0],
        i_p11[3:0],
        i_p12[3:0],
        i_p20[3:0],
        i_p21[3:0],
        i_p22[3:0]
    );

    //-------------------
    // stage 1 (SL : pipeline register - for sta)
    //-------------------
    logic [8:0] r_gx_r, r_gx_l, r_gy_b, r_gy_t;
    logic [7:0] r_sum_r, r_sum_g, r_sum_b;
    logic        r_win_valid_d1;
    logic [11:0] r_p22_d1;

    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_gx_r         <= 9'd0;
            r_gx_l         <= 9'd0;
            r_gy_b         <= 9'd0;
            r_gy_t         <= 9'd0;
            r_sum_r        <= 8'd0;
            r_sum_g        <= 8'd0;
            r_sum_b        <= 8'd0;
            r_win_valid_d1 <= 1'b0;
            r_p22_d1       <= 12'h000;
        end else begin
            r_gx_r         <= w_gx_r;
            r_gx_l         <= w_gx_l;
            r_gy_b         <= w_gy_b;
            r_gy_t         <= w_gy_t;
            r_sum_r        <= w_sum_r;
            r_sum_g        <= w_sum_g;
            r_sum_b        <= w_sum_b;
            r_win_valid_d1 <= i_win_valid;
            r_p22_d1       <= i_p22;
        end
    end

    //-------------------
    // stage 2 (CL)
    //-------------------
    logic [8:0] w_gx_abs, w_gy_abs;
    logic [9:0] w_mag;
    logic       w_edge;
    logic [3:0] w_r_q, w_g_q, w_b_q;

    assign w_gx_abs = (r_gx_r >= r_gx_l) ? (r_gx_r - r_gx_l) : (r_gx_l - r_gx_r);
    assign w_gy_abs = (r_gy_b >= r_gy_t) ? (r_gy_b - r_gy_t) : (r_gy_t - r_gy_b);
    assign w_mag = {1'b0, w_gx_abs} + {1'b0, w_gy_abs};
    assign w_edge = (w_mag > i_edge_th);

    assign w_r_q = f_quant(r_sum_r);
    assign w_g_q = f_quant(r_sum_g);
    assign w_b_q = f_quant(r_sum_b);

    //-------------------
    // stage 2 (SL : output register)
    //-------------------
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_rgb <= 12'h000;
        end else begin
            if (!r_win_valid_d1) o_rgb <= r_p22_d1;  // Border: pass through original pixel
            else if (w_edge) o_rgb <= 12'h000;  // Edge: black
            else o_rgb <= {w_r_q, w_g_q, w_b_q};  // Interior: quantized color
        end
    end
endmodule

// pixel filters
module vga_ov7670_pixel (
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic [ 2:0] i_filter_sel,
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic        i_de,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic [11:0] w_filterd;

    // CL(assign)
    assign w_filterd = 77 * i_rgb[11:8] + 150 * i_rgb[7:4] + 29 * i_rgb[3:0];
    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            o_rgb   <= 0;
        end else begin
            o_Hsync <= i_Hsync;
            o_Vsync <= i_Vsync;
            if (!i_de) begin
                o_rgb <= 0;
            end else begin
                case (i_filter_sel)
                    3'b000: begin
                        // non filter (bypass)
                        o_rgb <= i_rgb;
                    end
                    3'b001: begin
                        // gray filter
                        o_rgb <= {
                            w_filterd[11:8], w_filterd[11:8], w_filterd[11:8]
                        };
                    end
                    3'b010: begin
                        // invert filter
                        o_rgb <= ~i_rgb;
                    end
                    default: begin
                        // non filter (bypass)
                        o_rgb <= i_rgb;
                    end
                endcase
            end
        end
    end
endmodule


module chromakey (
    input logic i_clk,
    input logic i_rst,
    input logic [1:0] i_en,  // 00: bypass, 01: white, 10: sky, 11: beach
    input logic i_Hsync,
    input logic i_Vsync,
    input logic [9:0] i_Xpixel,
    input logic [9:0] i_Ypixel,
    input logic [11:0] i_rgb_max,
    input logic [11:0] i_rgb_min,
    input logic i_de,
    input logic [11:0] i_rgb,  // Camera image
    output logic o_Hsync,
    output logic o_Vsync,
    output logic o_de,
    output logic [11:0] o_rgb
);
    logic [3:0] r, g, b;
    logic is_green;
    logic [11:0] sky_rgb, beach_rgb;

    assign r = i_rgb[11:8];
    assign g = i_rgb[7:4];
    assign b = i_rgb[3:0];

    // Green detection: min <= value <= max (inclusive), within the active display area (i_de)
        // Green detection: green is sufficiently bright and exceeds red/blue by a sufficient margin
    logic [3:0] max_rb, g_min, g_diff;

    assign max_rb = (r > b) ? r : b;   // Maximum of red and blue
    assign g_min  = i_rgb_min[7:4];    // Minimum green brightness
    assign g_diff = i_rgb_min[3:0];    // Required green intensity margin

    assign is_green = i_de &&
                      (g >= g_min) &&
                      ({1'b0, g} >= {1'b0, max_rb} + {1'b0, g_diff});
    // Delay the camera path by 2 clocks to match bg_rom latency
    logic [11:0] rgb_d1, rgb_d2;
    logic grn_d1, grn_d2;
    logic h_d1, h_d2, v_d1, v_d2, de_d1, de_d2;

    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            {rgb_d1, rgb_d2}         <= '0;
            {grn_d1, grn_d2}         <= '0;
            {h_d1, h_d2, v_d1, v_d2} <= '1;
            {de_d1, de_d2}           <= '0;
        end else begin
            rgb_d1 <= i_rgb;
            rgb_d2 <= rgb_d1;
            grn_d1 <= is_green;
            grn_d2 <= grn_d1;
            h_d1   <= i_Hsync;
            h_d2   <= h_d1;
            v_d1   <= i_Vsync;
            v_d2   <= v_d1;
            de_d1  <= i_de;
            de_d2  <= de_d1;
        end
    end

    // Select the background based on the mode if green is detected
    logic [11:0] rgb;
    always_comb begin
        rgb = rgb_d2;
        if (grn_d2) begin
            case (i_en)
                2'b01:   rgb = 12'hFFF;
                2'b10:   rgb = sky_rgb;
                2'b11:   rgb = beach_rgb;
                default: rgb = rgb_d2;
            endcase
        end
    end

    // Output register (3-clock total delay, aligned sync/de/rgb)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_rgb   <= '0;
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            o_de    <= 1'b0;
        end else begin
            o_rgb   <= rgb;
            o_Hsync <= h_d2;
            o_Vsync <= v_d2;
            o_de    <= de_d2;
        end
    end

    bg_rom #(
        .MEM_FILE("bg_beach.mem")
    ) u_bg_beach_rom (
        .clk  (i_clk),
        .x    (i_Xpixel),
        .y    (i_Ypixel),
        .o_rgb(beach_rgb)
    );

    bg_rom #(
        .MEM_FILE("bg_sky.mem")
    ) u_bg_sky_rom (
        .clk  (i_clk),
        .x    (i_Xpixel),
        .y    (i_Ypixel),
        .o_rgb(sky_rgb)
    );
endmodule


module bg_rom #(
    parameter MEM_FILE = "bg_sky.mem"
) (
    input logic clk,
    input logic [9:0] x,  // VGA x (0~639)
    input logic [9:0] y,  // VGA y (0~479)
    output logic [11:0] o_rgb   // 2-clock delay (address register + output register)
);
    localparam W = 160, H = 120;

    (* rom_style = "distributed" *) logic [11:0] rom[0:W*H-1];
    initial $readmemh(MEM_FILE, rom);

    logic [14:0] addr;

    always_ff @(posedge clk) begin
        // Map coordinates outside the display area to address 0 (blanking is gated by i_de in is_green)
        if (x < 640 && y < 480) addr <= y[9:2] * W + x[9:2];
        else addr <= 15'd0;

        o_rgb <= rom[addr];
    end
endmodule
// pipeline
module vga_ov7670_pipeline (
    // clock, reset
    input  logic        i_clk,
    input  logic        i_rst,
    // port
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic r_Hsync_1, r_Vsync_1, r_Hsync_2, r_Vsync_2;
    logic [11:0] r_rgb_1, r_rgb_2;

    // CL(assign)
    assign o_Hsync = r_Hsync_2;
    assign o_Vsync = r_Vsync_2;
    assign o_rgb   = r_rgb_2;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            // sync
            r_Hsync_1 <= 1;
            r_Vsync_1 <= 1;
            r_Hsync_2 <= 1;
            r_Vsync_2 <= 1;
            // rgb
            r_rgb_1   <= 0;
            r_rgb_2   <= 0;
        end else begin
            // sync
            r_Hsync_1 <= i_Hsync;
            r_Vsync_1 <= i_Vsync;
            r_Hsync_2 <= r_Hsync_1;
            r_Vsync_2 <= r_Vsync_1;
            // rgb
            r_rgb_1   <= i_rgb;
            r_rgb_2   <= r_rgb_1;
        end
    end
endmodule

// ov7670_controller
module ov7670_controller #(
    parameter PIXEL_COL = 320,
    parameter PIXEL_ROW = 240
) (
    input  logic        i_pclk,
    input  logic        i_rst,
    input  logic        i_cam_href,
    input  logic        i_cam_vsync,
    input  logic [ 7:0] i_cam_data,
    output logic        o_we,
    output logic [16:0] o_waddr,
    output logic [15:0] o_wdata
);
    // localparameter

    // logic
    logic [15:0] r_pixel_data;
    logic r_flag;
    logic r_step;

    // CL(assign)
    assign o_wdata = r_pixel_data;

    // SL
    always_ff @(posedge i_pclk or posedge i_rst) begin
        if (i_rst) begin
            r_pixel_data <= 0;
            r_flag       <= 1'b1;
            r_step       <= 1'b0;
            o_we         <= 1'b0;
            o_waddr      <= 0;
        end else begin
            if (i_cam_vsync) begin
                r_pixel_data <= 0;
                r_flag       <= 1'b1;
                r_step       <= 1'b0;
                o_we         <= 1'b0;
                o_waddr      <= 0;
            end else if (i_cam_href) begin
                case (r_step)
                    1'b0: begin
                        r_pixel_data[15:8] <= i_cam_data;
                        r_step             <= ~r_step;
                        o_we               <= 1'b0;
                        if (r_flag) begin
                            r_flag <= 1'b0;
                        end else begin
                            o_waddr <= o_waddr + 1;
                        end
                    end
                    1'b1: begin
                        r_pixel_data[7:0] <= i_cam_data;
                        r_step            <= ~r_step;
                        o_we              <= 1'b1;
                    end
                endcase
            end else begin
                r_step <= 1'b0;
                o_we   <= 1'b0;
            end
        end
    end

endmodule

// framebuffer (64K + 11264 split: reduce wasted BRAM)
module framebuffer (
    // write side
    input  logic        i_wclk,
    input  logic        i_we,
    input  logic [16:0] i_waddr,
    input  logic [15:0] i_wdata,
    // read side
    input  logic        i_rclk,
    input  logic        i_re,
    input  logic [16:0] i_raddr,
    output logic [15:0] o_rdata
);
    // localparameter
    localparam int DEPTH = 320 * 240;  // 76800
    localparam int LO_DEPTH = 65536;  // Address 0-65535
    localparam int HI_DEPTH = DEPTH - LO_DEPTH;   // Address 65536-76799 (11264 entries)

    // logic
    logic [15:0] mem_lo[0:LO_DEPTH-1];
    logic [15:0] mem_hi[0:HI_DEPTH-1];
    logic [15:0] r_lo, r_hi;
    logic r_sel;

    // SL(write)
    always_ff @(posedge i_wclk) begin
        if (i_we) begin
            if (i_waddr[16]) mem_hi[i_waddr[13:0]] <= i_wdata;  // 65536 or higher
            else mem_lo[i_waddr[15:0]] <= i_wdata;
        end
    end

    // SL(read): 1-clock delay (same as original)
    always_ff @(posedge i_rclk) begin
        if (i_re) begin
            r_lo  <= mem_lo[i_raddr[15:0]];
            r_hi  <= mem_hi[i_raddr[13:0]];
            r_sel <= i_raddr[16];
        end
    end

    // CL
    assign o_rdata = r_sel ? r_hi : r_lo;

endmodule

// framebuffer_reader (stored YUV422 -> RGB444 + 4x4 dithering, pipelined version)
//  One framebuffer entry = {Y, U} (even camera pixel) or {Y, V} (odd camera pixel)
//  Latency: BRAM 1 + s1 + s2 + s3 = 4 clocks = 1 VGA pixel (100 MHz, 4 clocks per pixel)
module framebuffer_reader #(
    parameter COL = 800,
    parameter ROW = 525
) (
    input  logic        i_clk,
    input  logic        i_rst,
    // control signal
    input  logic        i_de,
    input  logic [ 9:0] i_Xpixel,
    input  logic [ 9:0] i_Ypixel,
    // ROM port
    output logic [16:0] o_addr,
    input  logic [15:0] i_data,
    // external port
    output logic [11:0] o_rgb
);
    // Delay control signals {de, y[1:0], x[1:0]} to align with the data
    logic [4:0]
        r_ctl0, r_ctl1, r_ctl2, r_ctl3;  // r_ctl0: aligned with i_data

    // s1: U/V pairing
    logic [7:0] r_u, r_v;  // Most recently read U and V
    logic [7:0] w_u, w_v;
    logic [7:0] s1_y;
    logic signed [8:0] s1_du, s1_dv;  // U-128, V-128

    // s2: Multiplication (coefficients x256: 1.402=359, 0.344=88, 0.714=183, 1.772=454)
    logic [7:0] s2_y;
    logic signed [17:0] s2_rv, s2_gu, s2_gv, s2_bu;

    // s3: Addition (result x256)
    logic signed [17:0] s3_r, s3_g, s3_b;

    // Output: clipping + dithering
    logic [7:0] w_r8, w_g8, w_b8;
    logic [3:0] w_d;
    logic [8:0] w_rd, w_gd, w_bd;

    function automatic logic [7:0] sat8(input logic signed [17:0] x);
        if (x < 0) return 8'd0;
        else if (x > 18'sd65535) return 8'd255;
        else return x[15:8];
    endfunction

    // Address generation is unchanged
    assign o_addr = (i_de) ? i_Xpixel[9:1] + (320 * (i_Ypixel[9:1])) : 0;

    // Even pixels borrow V and odd pixels borrow U from the preceding entry (r_ctl0[1] = camera x parity)
    assign w_u = r_ctl0[1] ? r_u : i_data[7:0];
    assign w_v = r_ctl0[1] ? i_data[7:0] : r_v;

    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_ctl0 <= 0;
            r_ctl1 <= 0;
            r_ctl2 <= 0;
            r_ctl3 <= 0;
            r_u    <= 8'd128;
            r_v <= 8'd128;
            s1_y   <= 0;
            s1_du <= 0;
            s1_dv <= 0;
            s2_y   <= 0;
            s2_rv <= 0;
            s2_gu <= 0;
            s2_gv <= 0;
            s2_bu <= 0;
            s3_r   <= 0;
            s3_g  <= 0;
            s3_b  <= 0;
        end else begin
            // Control signal delay
            r_ctl0 <= {i_de, i_Ypixel[1:0], i_Xpixel[1:0]};
            r_ctl1 <= r_ctl0;
            r_ctl2 <= r_ctl1;
            r_ctl3 <= r_ctl2;

            // s1
            if (r_ctl0[1]) r_v <= i_data[7:0];
            else r_u <= i_data[7:0];
            s1_y  <= i_data[15:8];
            s1_du <= $signed({1'b0, w_u}) - 9'sd128;
            s1_dv <= $signed({1'b0, w_v}) - 9'sd128;

            // s2
            s2_y  <= s1_y;
            s2_rv <= 18'sd359 * s1_dv;
            s2_gu <= 18'sd88 * s1_du;
            s2_gv <= 18'sd183 * s1_dv;
            s2_bu <= 18'sd454 * s1_du;

            // s3
            s3_r  <= $signed({2'b00, s2_y, 8'd0}) + s2_rv;
            s3_g  <= $signed({2'b00, s2_y, 8'd0}) - s2_gu - s2_gv;
            s3_b  <= $signed({2'b00, s2_y, 8'd0}) + s2_bu;
        end
    end

    // 8-bit -> 4-bit, 4x4 Bayer dithering
    //    0  8  2 10
    //   12  4 14  6
    //    3 11  1  9
    //   15  7 13  5
    assign w_r8 = sat8(s3_r);
    assign w_g8 = sat8(s3_g);
    assign w_b8 = sat8(s3_b);
    // r_ctl3 = {de, y1, y0, x1, x0}
    assign w_d = {
        r_ctl3[0] ^ r_ctl3[2], r_ctl3[2], r_ctl3[1] ^ r_ctl3[3], r_ctl3[3]
    };
    assign w_rd = w_r8 + w_d;
    assign w_gd = w_g8 + w_d;
    assign w_bd = w_b8 + w_d;

    assign o_rgb = (r_ctl3[4]) ? {(w_rd[8] ? 4'hF : w_rd[7:4]),
                                  (w_gd[8] ? 4'hF : w_gd[7:4]),
                                  (w_bd[8] ? 4'hF : w_bd[7:4])} : 12'h000;
endmodule


// vga_ov7670_decoder
module vga_ov7670_decoder #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // external port
    output logic                       o_Hsync,
    output logic                       o_Vsync,
    // control signal
    output logic                       o_pclk,
    output logic [$clog2(COL) - 1 : 0] o_Xpixel,
    output logic [$clog2(ROW) - 1 : 0] o_Ypixel,
    output logic                       o_de
);
    // logic
    logic w_pclk;
    logic [$clog2(COL) - 1 : 0] w_Hcounter;
    logic [$clog2(ROW) - 1 : 0] w_Vcounter;

    // CL(assign)
    assign o_pclk = w_pclk;

    // pclk_gen instantiation
    pclk_gen U_PCLK_GEN (
        .i_clk (i_clk),
        .i_rst (i_rst),
        .o_pclk(w_pclk)
    );

    // pixel_counter instantiation
    pixel_counter U_PIXEL_COUNTER (
        .i_clk     (i_clk),
        .i_rst     (i_rst),
        .i_pclk    (w_pclk),
        .o_Hcounter(w_Hcounter),  // 10bit
        .o_Vcounter(w_Vcounter)   // 10bit
    );

    // counter_decoder instantiation
    counter_decoder U_COUNTER_DECODER (
        .i_clk     (i_clk),
        .i_rst     (i_rst),
        .i_Hcounter(w_Hcounter),  // 10bit
        .i_Vcounter(w_Vcounter),  // 10bit
        .o_Hsync   (o_Hsync),
        .o_Vsync   (o_Vsync),
        .o_de      (o_de),
        .o_Xpixel  (o_Xpixel),    // 10bit
        .o_Ypixel  (o_Ypixel)     // 10bit
    );

endmodule

// counter_decoder
module counter_decoder #(
    parameter COL = 800,
    parameter COL_VISIBLE_AREA = 640,
    parameter COL_FRONT_PORCH = 16,
    parameter COL_SYNC_PULSE = 96,
    parameter COL_BACK_PORCH = 48,
    parameter ROW = 525,
    parameter ROW_VISIBLE_AREA = 480,
    parameter ROW_FRONT_PORCH = 10,
    parameter ROW_SYNC_PULSE = 2,
    parameter ROW_BACK_PORCH = 33
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // counter
    input  logic [$clog2(COL) - 1 : 0] i_Hcounter,  // 10bit
    input  logic [$clog2(ROW) - 1 : 0] i_Vcounter,  // 10bit
    // external port
    output logic                       o_Hsync,
    output logic                       o_Vsync,
    // control signal
    output logic                       o_de,
    output logic [$clog2(COL) - 1 : 0] o_Xpixel,    // 10bit
    output logic [$clog2(ROW) - 1 : 0] o_Ypixel     // 10bit
);
    // logic(for 1 cycle delay)
    logic w_Hsync, w_Vsync;
    logic r_Hsync, r_Vsync;

    // SL(sync 1 cycle delay)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_Hsync <= 1'b1;
            r_Vsync <= 1'b1;
        end else begin
            r_Hsync <= w_Hsync;
            r_Vsync <= w_Vsync;
        end
    end


    // CL(assign)
    assign o_Xpixel = i_Hcounter;
    assign o_Ypixel = i_Vcounter;

    assign w_Hsync = !((i_Hcounter >= (COL_VISIBLE_AREA + COL_FRONT_PORCH)) && (i_Hcounter < (COL_VISIBLE_AREA + COL_FRONT_PORCH + COL_SYNC_PULSE)));
    assign w_Vsync = !((i_Vcounter >= (ROW_VISIBLE_AREA + ROW_FRONT_PORCH)) && (i_Vcounter < (ROW_VISIBLE_AREA + ROW_FRONT_PORCH + ROW_SYNC_PULSE)));

    assign o_Hsync = r_Hsync;
    assign o_Vsync = r_Vsync;


    assign o_de = (i_Hcounter < COL_VISIBLE_AREA) && (i_Vcounter < ROW_VISIBLE_AREA);
endmodule


// pixel_counter
module pixel_counter #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // port
    input  logic                       i_pclk,
    output logic [$clog2(COL) - 1 : 0] o_Hcounter,  // 10bit
    output logic [$clog2(ROW) - 1 : 0] o_Vcounter   // 10bit
);

    // SL(for o_Hcounter)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hcounter <= 0;
        end else begin
            if (i_pclk) begin
                if (o_Hcounter == COL - 1) begin
                    o_Hcounter <= 0;
                end else begin
                    o_Hcounter <= o_Hcounter + 1;
                end
            end
        end
    end

    // SL(for o_Vcounter)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Vcounter <= 0;
        end else begin
            if (i_pclk) begin
                if (o_Hcounter == COL - 1) begin
                    if (o_Vcounter == ROW - 1) begin
                        o_Vcounter <= 0;
                    end else begin
                        o_Vcounter <= o_Vcounter + 1;
                    end
                end
            end
        end
    end
endmodule

// pclk_gen
module pclk_gen (
    // clock, reset
    input  logic i_clk,
    input  logic i_rst,
    // port
    output logic o_pclk
);

    // logic
    logic [1:0] r_counter;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_counter <= 0;
            o_pclk <= 1'b0;
        end else begin
            if (r_counter == 2'd1) begin
                r_counter <= 0;
                o_pclk    <= 1'b1;
            end else begin
                r_counter <= r_counter + 1;
                o_pclk    <= 1'b0;
            end
        end
    end

endmodule

