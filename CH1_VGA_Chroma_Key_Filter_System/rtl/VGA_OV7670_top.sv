`timescale 1ns / 1ps

// vga_lenna_top
module vga_ov7670_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic       i_clk,
    input  logic       i_rst,
    // sw
    // input  logic       i_gray_sw,
    // input  logic       i_bin_sw,
    // input  logic       i_inv_sw,
    // input  logic [3:0] i_bin_threshold_sw,
    // input  logic       i_sobel_sw,
    // input  logic [3:0] i_sobel_threshold_sw,
    input  logic [3:0] i_mode_sw,
    // external port(OV7670)
    // output logic       o_clk_25,
    input  logic       i_cam_clk,
    input  logic       i_cam_href,
    input  logic       i_cam_vsync,
    input  logic [7:0] i_cam_data,
    // external port(VGA)
    output logic       o_Hsync,
    output logic       o_Vsync,
    output logic [3:0] o_port_red,
    output logic [3:0] o_port_green,
    output logic [3:0] o_port_blue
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
    logic s_Hsync, s_Vsync;
    logic [11:0] w_rgb, e_rgb, h_rgb, s_rgb, w_rgb_out;

    // CL(assign)
    assign w_rst_n = !i_rst;
    assign {o_port_red, o_port_green, o_port_blue} = w_rgb_out;

    //
    // clk_wiz_0 U_OV7670_CLK_GEN (
    //     // clock out ports
    //     .o_clk_out_100(w_clk_100),
    //     .o_clk_out_25 (o_clk_25),
    //     // status and control signals
    //     .reset        (i_rst),      // input reset
    //     // clock in ports
    //     .clk_in1      (i_clk)       // input clk_in1
    // );

    // sobel
    vga_ov7670_sobel U_VGA_FILTER_SOBEL (
        // clock, reset
        .i_clk            (i_clk),
        .i_rst            (i_rst),
        // port
        .i_Hsync          (s_Hsync),
        .i_Vsync          (s_Vsync),
        .i_pclk           (w_pclk),
        .i_de             (w_de),
        .i_Xpixel         (w_Xpixel),
        .i_Ypixel         (w_Ypixel),
        .i_sobel_en       (i_mode_sw[3]),
        .i_sobel_threshold(4'd12),
        .i_rgb            (s_rgb),
        .o_Hsync          (o_Hsync),
        .o_Vsync          (o_Vsync),
        .o_rgb            (w_rgb_out)
    );


    // filter_binary instantiation
    vga_ov7670_binary U_VGA_FILTER_BINARY (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_bin_en   (i_mode_sw[1]),
        .i_invert   (i_mode_sw[2]),
        .i_threshold(4'd12),
        .i_Hsync    (h_Hsync),
        .i_Vsync    (h_Vsync),
        .i_rgb      (h_rgb),
        .o_Hsync    (s_Hsync),
        .o_Vsync    (s_Vsync),
        .o_rgb      (s_rgb)
    );


    // filter_gray instantiation
    vga_ov7670_gray U_VGA_FILTER_GRAY (
        .i_clk    (i_clk),
        .i_rst    (i_rst),
        .i_gray_en(i_mode_sw[0]),
        .i_Hsync  (e_Hsync),
        .i_Vsync  (e_Vsync),
        .i_rgb    (e_rgb),
        .o_Hsync  (h_Hsync),
        .o_Vsync  (h_Vsync),
        .o_rgb    (h_rgb)
    );


    // pipeline instantiation
    vga_ov7670_pipeline U_OV7670_PIPELINE (
        // clock, reset
        .i_clk  (i_clk),
        .i_rst  (i_rst),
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
        .i_rst      (i_rst),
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
        .i_rclk (w_clk_100),
        .i_re   (1'b1),
        .i_raddr(w_raddr),
        .o_rdata(w_rdata)
    );

    //  framebuffer_reader
    framebuffer_reader U_FRAMEBUFFER_READER (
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
        .i_rst   (i_rst),
        // port
        .o_Hsync (w_Hsync),
        .o_Vsync (w_Vsync),
        .o_pclk  (w_pclk),
        .o_Xpixel(w_Xpixel),
        .o_Ypixel(w_Ypixel),
        .o_de    (w_de)
    );
endmodule

// filters
// sobel_filter
module vga_ov7670_sobel #(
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
    input  logic                     i_sobel_en,
    input  logic [              3:0] i_sobel_threshold,
    input  logic [             11:0] i_rgb,
    output logic                     o_Hsync,
    output logic                     o_Vsync,
    output logic [             11:0] o_rgb
);
    // logic
    logic [3:0] w_gray;

    //-------------------
    // linebuffer 2line
    //-------------------
    logic [3:0] r_line1[0:639];
    logic [3:0] r_line2[0:639];

    // CL(assign)
    assign w_gray = i_rgb[11:8];

    // SL
    always_ff @(posedge i_clk) begin
        if (i_pclk && i_de) begin
            r_line1[i_Xpixel] <= w_gray;
            r_line2[i_Xpixel] <= r_line1[i_Xpixel];
        end
    end


    //-------------------
    // 3x3 window
    // pixel value
    //-------------------
    logic [3:0] r_p00, r_p01, r_p02;
    logic [3:0] r_p10, r_p11, r_p12;
    logic [3:0] r_p20, r_p21, r_p22;
    logic r_win_valid;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            {r_p00, r_p01, r_p02, r_p10, r_p11, r_p12, r_p20, r_p21, r_p22} <= 0;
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
                r_p22 <= w_gray;
                r_win_valid <= (i_Xpixel >= 2) && (i_Ypixel >= 2);
            end
        end
    end


    //-------------------
    // sobel filter operation
    //-------------------
    logic signed [7:0] w_gx, w_gy;
    logic [6:0] w_abs_gx, w_abs_gy;
    logic [7:0] w_mag;
    logic w_is_edge;

    // CL(assign)
    assign w_gx = (r_p02 + 2 * r_p12 + r_p22) - (r_p00 + 2 * r_p10 + r_p20);
    assign w_gy = (r_p20 + 2 * r_p21 + r_p22) - (r_p00 + 2 * r_p01 + r_p02);
    assign w_abs_gx = (w_gx < 0) ? -w_gx : w_gx;
    assign w_abs_gy = (w_gy < 0) ? -w_gy : w_gy;
    assign w_mag = w_abs_gx + w_abs_gy;
    assign w_is_edge = r_win_valid && (w_mag > i_sobel_threshold);

    //-------------------
    // sobel filter operation
    //-------------------
    logic r_Hsync_d1, r_Vsync_d1, r_de_d1;
    logic [11:0] r_rgb_d1;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_Hsync_d1 <= 1'b1;
            r_Vsync_d1 <= 1'b1;
            o_Hsync    <= 1'b1;
            o_Vsync    <= 1'b1;
            r_de_d1    <= 1'b0;
            r_rgb_d1   <= 0;
            o_rgb      <= 0;
        end else begin
            // 1 pixel delay
            r_Hsync_d1 <= i_Hsync;
            r_Vsync_d1 <= i_Vsync;
            r_de_d1    <= i_de;
            r_rgb_d1   <= i_rgb;
            // 2 pixel delay
            o_Hsync    <= r_Hsync_d1;
            o_Vsync    <= r_Vsync_d1;
            if (i_sobel_en) o_rgb <= (r_de_d1 && w_is_edge) ? 12'hFFF : 12'h000;
            else o_rgb <= r_rgb_d1;
        end
    end
endmodule

// binary_filter
module vga_ov7670_binary (
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic        i_bin_en,
    input  logic        i_invert,
    input  logic [ 3:0] i_threshold,
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic [ 3:0] w_gray;
    logic        w_over;
    logic [11:0] w_bin_rgb;

    // CL(assign)
    assign w_gray = i_rgb[11:8];
    assign w_over = (w_gray >= i_threshold) ^ i_invert;
    assign w_bin_rgb = w_over ? 12'hFFF : 12'h000;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            o_rgb   <= 0;
        end else begin
            o_Hsync <= i_Hsync;
            o_Vsync <= i_Vsync;
            o_rgb   <= i_bin_en ? w_bin_rgb : i_rgb;
        end
    end
endmodule

// gray_filter
module vga_ov7670_gray (
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic        i_gray_en,
    input  logic        i_Hsync,
    input  logic        i_Vsync,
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
            o_rgb <= i_gray_en ? {w_filterd[11:8],w_filterd[11:8],w_filterd[11:8]} : i_rgb;
        end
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
    // r_Hsync_3,
    // r_Vsync_3,
    // r_Hsync_4,
    // r_Vsync_4;
    logic [11:0] r_rgb_1, r_rgb_2;  //, r_rgb_3, r_rgb_4;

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
            // r_Hsync_3 <= 1;
            // r_Vsync_3 <= 1;
            // r_Hsync_4 <= 1;
            // r_Vsync_4 <= 1;
            // rgb
            r_rgb_1   <= 0;
            r_rgb_2   <= 0;
            // r_rgb_3   <= 0;
            // r_rgb_4   <= 0;
        end else begin
            // sync
            r_Hsync_1 <= i_Hsync;
            r_Vsync_1 <= i_Vsync;
            r_Hsync_2 <= r_Hsync_1;
            r_Vsync_2 <= r_Vsync_1;
            // r_Hsync_3 <= r_Hsync_2;
            // r_Vsync_3 <= r_Vsync_2;
            // r_Hsync_4 <= r_Hsync_3;
            // r_Vsync_4 <= r_Vsync_3;
            // rgb
            r_rgb_1   <= i_rgb;
            r_rgb_2   <= r_rgb_1;
            // r_rgb_3   <= r_rgb_2;
            // r_rgb_4   <= r_rgb_3;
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
    localparam PIXEL = PIXEL_COL * PIXEL_ROW;

    // logic
    logic [15:0] r_pixel_data;
    logic r_flag;
    logic r_step;
    logic [$clog2(PIXEL) - 1:0] r_pixel_cnt;

    // CL(assign)
    assign o_wdata = r_pixel_data;

    // SL
    always_ff @(posedge i_pclk or posedge i_rst) begin
        if (i_rst) begin
            r_pixel_data <= 0;
            r_flag       <= 1'b0;
            r_step       <= 1'b0;
            o_we         <= 1'b0;
            o_waddr      <= 0;
        end else begin
            if (i_cam_vsync) begin
                r_pixel_data <= 0;
                r_flag       <= 1'b0;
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
            end
            else o_we <= 1'b0;
        end
    end

endmodule

// framebuffer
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
    // logic
    logic [15:0] mem[0:320*240 - 1];

    // CL

    // SL(write)
    always_ff @(posedge i_wclk) begin
        if (i_we) begin
            mem[i_waddr] <= i_wdata;
        end
    end

    // SL(read)
    always_ff @(posedge i_rclk) begin
        if (i_re) begin
            o_rdata <= mem[i_raddr];
        end
    end

endmodule

// framebuffer_reader
module framebuffer_reader #(
    parameter COL = 800,
    parameter ROW = 525
) (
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
    // logic
    // logic w_dispArea;

    // CL(assign)
    // assign w_dispArea = i_de && (i_Xpixel < 320) && (i_Ypixel < 240);

    assign o_addr = (i_de) ? i_Xpixel[9:1] + (320 * (i_Ypixel[9:1])) : 0;
    // : (!i_mode && w_dispArea) ?(i_Xpixel) + (320 * (i_Ypixel))  : 0;
    assign o_rgb  = (i_de) ? {i_data[15:12], i_data[10:7], i_data[4:1]} : 0;
    // : (!i_mode && w_dispArea) ? {i_data[15:12], i_data[10:7], i_data[4:1]} : 0;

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
            if (r_counter == 2'd3) begin
                r_counter <= 0;
                o_pclk    <= 1'b1;
            end else begin
                r_counter <= r_counter + 1;
                o_pclk    <= 1'b0;
            end
        end
    end

endmodule


// `timescale 1ns / 1ps

// // vga_decoder
// module vga_filter_decoder #(
//     parameter COL = 800,
//     parameter ROW = 525
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // external port
//     output logic                       o_Hsync,
//     output logic                       o_Vsync,
//     // control signal
//     output logic [$clog2(COL) - 1 : 0] o_Xpixel,
//     output logic [$clog2(ROW) - 1 : 0] o_Ypixel,
//     output logic                       o_de
// );
//     // logic
//     logic w_pclk;
//     logic [$clog2(COL) - 1 : 0] w_Hcounter;
//     logic [$clog2(ROW) - 1 : 0] w_Vcounter;

//     // pclk_gen instantiation
//     pclk_gen U_PCLK_GEN (
//         .i_clk (i_clk),
//         .i_rst (i_rst),
//         .o_pclk(w_pclk)
//     );

//     // pixel_counter instantiation
//     pixel_counter U_PIXEL_COUNTER (
//         .i_clk     (i_clk),
//         .i_rst     (i_rst),
//         .i_pclk    (w_pclk),
//         .o_Hcounter(w_Hcounter),  // 10bit
//         .o_Vcounter(w_Vcounter)   // 10bit
//     );

//     // counter_decoder instantiation
//     counter_decoder U_COUNTER_DECODER (
//         .i_Hcounter(w_Hcounter),  // 10bit
//         .i_Vcounter(w_Vcounter),  // 10bit
//         .o_Hsync   (o_Hsync),
//         .o_Vsync   (o_Vsync),
//         .o_de      (o_de),
//         .o_Xpixel  (o_Xpixel),    // 10bit
//         .o_Ypixel  (o_Ypixel)     // 10bit
//     );

// endmodule

// // counter_decoder
// module counter_decoder #(
//     parameter COL = 800,
//     parameter COL_VISIBLE_AREA = 640,
//     parameter COL_FRONT_PORCH = 16,
//     parameter COL_SYNC_PULSE = 96,
//     parameter COL_BACK_PORCH = 48,
//     parameter ROW = 525,
//     parameter ROW_VISIBLE_AREA = 480,
//     parameter ROW_FRONT_PORCH = 10,
//     parameter ROW_SYNC_PULSE = 2,
//     parameter ROW_BACK_PORCH = 33
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // counter
//     input  logic [$clog2(COL) - 1 : 0] i_Hcounter,  // 10bit
//     input  logic [$clog2(ROW) - 1 : 0] i_Vcounter,  // 10bit
//     // external port
//     output logic                       o_Hsync,
//     output logic                       o_Vsync,
//     // control signal
//     output logic                       o_de,
//     output logic [$clog2(COL) - 1 : 0] o_Xpixel,    // 10bit
//     output logic [$clog2(ROW) - 1 : 0] o_Ypixel     // 10bit
// );
//     // logic(for 1 cycle delay)
//     logic w_Hsync, w_Vsync;
//     logic r_Hsync, r_Vsync;

//     // SL(sync 1 cycle delay)
//     always_ff @(posedge i_clk) begin
//         if (i_rst) begin
//             r_Hsync <= 1'b1;
//             r_Vsync <= 1'b1;
//         end else begin
//             r_Hsync <= w_Hsync;
//             r_Vsync <= w_Vsync;
//         end
//     end


//     // CL(assign)
//     assign o_Xpixel = i_Hcounter;
//     assign o_Ypixel = i_Vcounter;

//     assign w_Hsync = !((i_Hcounter >= (COL_VISIBLE_AREA + COL_FRONT_PORCH)) && (i_Hcounter < (COL_VISIBLE_AREA + COL_FRONT_PORCH + COL_SYNC_PULSE)));
//     assign w_Vsync = !((i_Vcounter >= (ROW_VISIBLE_AREA + ROW_FRONT_PORCH)) && (i_Vcounter < (ROW_VISIBLE_AREA + ROW_FRONT_PORCH + ROW_SYNC_PULSE)));

//     assign o_de = (i_Hcounter < COL_VISIBLE_AREA) && (i_Vcounter < ROW_VISIBLE_AREA);
// endmodule


// // pixel_counter
// module pixel_counter #(
//     parameter COL = 800,
//     parameter ROW = 525
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // port
//     input  logic                       i_pclk,
//     output logic [$clog2(COL) - 1 : 0] o_Hcounter,  // 10bit
//     output logic [$clog2(ROW) - 1 : 0] o_Vcounter   // 10bit
// );

//     // SL(for o_Hcounter)
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             o_Hcounter <= 0;
//         end else begin
//             if (i_pclk) begin
//                 if (o_Hcounter == COL - 1) begin
//                     o_Hcounter <= 0;
//                 end else begin
//                     o_Hcounter <= o_Hcounter + 1;
//                 end
//             end
//         end
//     end

//     // SL(for o_Vcounter)
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             o_Vcounter <= 0;
//         end else begin
//             if (i_pclk) begin
//                 if (o_Hcounter == COL - 1) begin
//                     if (o_Vcounter == ROW - 1) begin
//                         o_Vcounter <= 0;
//                     end else begin
//                         o_Vcounter <= o_Vcounter + 1;
//                     end
//                 end
//             end
//         end
//     end
// endmodule

// // pclk_gen
// module pclk_gen (
//     // clock, reset
//     input  logic i_clk,
//     input  logic i_rst,
//     // port
//     output logic o_pclk
// );

//     // logic
//     logic [1:0] r_counter;

//     // SL
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             r_counter <= 0;
//             o_pclk <= 1'b0;
//         end else begin
//             if (r_counter == 2'd3) begin
//                 r_counter <= 0;
//                 o_pclk    <= 1'b1;
//             end else begin
//                 r_counter <= r_counter + 1;
//                 o_pclk    <= 1'b0;
//             end
//         end
//     end

// endmodule
