`timescale 1ns / 1ps

module ov7670_sccb_top #(
    parameter logic [6:0] SLAVE_ID = 7'h21  // 쓰기 0x42, 읽기 0x43
) (
    input  logic       clk,
    input  logic       rst,
    // transaction port
    input  logic       start,
    input  logic       rw,        // 0: write, 1: read
    input  logic [7:0] reg_addr,
    input  logic [7:0] wr_data,
    output logic [7:0] rd_data,
    output logic       busy,
    output logic       done,      // 다음 start신호까지 유지
    output logic       ack_err,
    // external sccb port
    output logic       sioc,
    inout  wire        siod
);

    logic siod_o, siod_i;

    assign siod   = siod_o ? 1'bz : 1'b0;
    assign siod_i = siod;

    ov7670_sccb #(.SLAVE_ID(SLAVE_ID)) u_ov7670_sccb (.*);

endmodule

module ov7670_sccb #(
    parameter logic [6:0] SLAVE_ID = 7'h21  // 쓰기 0x42, 읽기 0x43
) (
    input  logic       clk,
    input  logic       rst,
    // transaction port
    input  logic       start,
    input  logic       rw,        // 0: write, 1: read
    input  logic [7:0] reg_addr,
    input  logic [7:0] wr_data,
    output logic [7:0] rd_data,
    output logic       busy,
    output logic       done,      // 다음 start신호까지 유지
    output logic       ack_err,
    // sccb
    output logic       sioc,
    output logic       siod_o,
    input  logic       siod_i
);

    typedef enum logic [2:0] {
        IDLE,
        START,
        ID_PHASE,
        REG_PHASE,
        WRITE_PHASE,
        READ_PHASE,
        STOP
    } sccb_state_e;

    sccb_state_e sccb_state;

    logic [8:0] sccb_cnt;
    logic [1:0] sccb_gen;
    logic sioc_r, siod_r_o;
    logic [8:0] tx_data_r;
    logic [7:0] rx_data_r;
    logic [3:0] bit_cnt;
    logic rw_r, rd_phase_r;
    logic [7:0] reg_r, data_r;
    logic start_r0, start_r1, start_r2, start_flag;

    wire bit_end = (sccb_gen == 2'b11) && (sccb_cnt == 249);
    wire half = (sccb_gen == 2'b01) && (sccb_cnt == 249);

    // =====================================================================================
    // assign
    // =====================================================================================
    assign sioc   = sioc_r;
    assign siod_o = siod_r_o;
    // =====================================================================================
    // sync gen
    // =====================================================================================
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            start_r0   <= 1'b0;
            start_r1   <= 1'b0;
            start_r2   <= 1'b0;
            start_flag <= 1'b0;
        end else begin
            start_r0 <= start;
            start_r1 <= start_r0;
            start_r2 <= start_r1;
            if ((!start_r2) && start_r1) begin
                start_flag <= 1'b1;
            end else begin
                start_flag <= 1'b0;
            end
        end
    end
    // =====================================================================================
    // sccb tick gen
    // =====================================================================================
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            sccb_cnt <= 0;
            sccb_gen <= 2'b00;
        end else begin
            if (sccb_state == IDLE) begin
                sccb_gen <= 2'b00;
                sccb_cnt <= 0;
            end else begin
                if (sccb_cnt == 249) begin
                    sccb_cnt <= 0;
                    sccb_gen <= sccb_gen + 1;
                end else begin
                    sccb_cnt <= sccb_cnt + 1;
                end
            end
        end
    end
    // =====================================================================================
    // FSM
    // =====================================================================================
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            sccb_state <= IDLE;
            sioc_r <= 1'b1;
            siod_r_o <= 1'b1;
            ack_err <= 1'b0;
            done <= 1'b0;
            busy <= 1'b0;
            rd_phase_r <= 1'b0;
            rd_data <= 0;
        end else begin
            case (sccb_state)
                IDLE: begin
                    busy    <= 1'b0;
                    sioc_r   <= 1'b1;
                    siod_r_o <= 1'b1;
                    if (start_flag) begin
                        busy    <= 1'b1;
                        done <= 1'b0;
                        rw_r    <= rw;
                        reg_r   <= reg_addr;
                        data_r  <= wr_data;
                        rd_phase_r <= 1'b0;
                        ack_err <= 1'b0;
                        sccb_state <= START;
                    end
                end
                START: begin
                    case (sccb_gen)
                        2'b00: begin
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b1;
                        end
                        2'b01: begin
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b1;
                        end
                        2'b10: begin  // start
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b0;
                        end
                        2'b11: begin
                            sioc_r   <= 1'b0;
                            siod_r_o <= 1'b0;
                            if (bit_end) begin
                                tx_data_r <= {
                                    SLAVE_ID, rd_phase_r, 1'b1
                                };  // ID 7비트 + read도 첫구간은 쓰기 + don't care
                                bit_cnt <= 0;
                                sccb_state <= ID_PHASE;
                            end
                        end
                    endcase
                end
                ID_PHASE: begin
                    sioc_r   <= (sccb_gen == 2'b01) || (sccb_gen == 2'b10);
                    siod_r_o <= tx_data_r[8];
                    if (half && bit_cnt == 8) begin
                        ack_err <= ack_err | siod_i;
                    end
                    if (bit_end) begin
                        if (bit_cnt == 8) begin
                            bit_cnt <= 0;
                            if (rd_phase_r) begin
                                tx_data_r  <= 9'h1FF;  // 9비트 내내 Z
                                sccb_state <= READ_PHASE;
                            end else begin
                                tx_data_r  <= {reg_r, 1'b1};
                                sccb_state <= REG_PHASE;
                            end
                        end else begin
                            bit_cnt   <= bit_cnt + 1;
                            tx_data_r <= {tx_data_r[7:0], 1'b1};
                        end
                    end
                end
                REG_PHASE: begin
                    sioc_r   <= (sccb_gen == 2'b01) || (sccb_gen == 2'b10);
                    siod_r_o <= tx_data_r[8];
                    if (half && bit_cnt == 8) begin
                        ack_err <= ack_err | siod_i;
                    end
                    if (bit_end) begin
                        if (bit_cnt == 8) begin  // end of REG_PHASE
                            bit_cnt <= 0;
                            if (rw_r) begin
                                sccb_state <= STOP;
                            end else begin
                                tx_data_r <= {
                                    data_r, 1'b1
                                };  // write_phase 에 보낼 데이터
                                sccb_state <= WRITE_PHASE;
                            end
                        end else begin  // running REG_PHASE
                            bit_cnt   <= bit_cnt + 1;
                            tx_data_r <= {tx_data_r[7:0], 1'b1};
                        end
                    end
                end
                WRITE_PHASE: begin
                    sioc_r   <= (sccb_gen == 2'b01) || (sccb_gen == 2'b10);
                    siod_r_o <= tx_data_r[8];
                    if (half && bit_cnt == 8) begin
                        ack_err <= ack_err | siod_i;
                    end
                    if (bit_end) begin
                        if (bit_cnt == 8) begin  // end of write
                            bit_cnt    <= 0;
                            sccb_state <= STOP;
                        end else begin
                            bit_cnt   <= bit_cnt + 1;
                            tx_data_r <= {tx_data_r[7:0], 1'b1};
                        end
                    end
                end
                READ_PHASE: begin
                    sioc_r   <= (sccb_gen == 2'b01) || (sccb_gen == 2'b10);
                    siod_r_o <= tx_data_r[8];
                    if (half && bit_cnt < 8) begin
                        rx_data_r <= {rx_data_r[6:0], siod_i};  // MSB 먼저
                    end
                    if (bit_end) begin
                        if (bit_cnt == 8) begin
                            bit_cnt    <= 0;
                            rd_data    <= rx_data_r;
                            sccb_state <= STOP;
                        end else begin
                            bit_cnt   <= bit_cnt + 1;
                            tx_data_r <= {tx_data_r[7:0], 1'b1};
                        end
                    end
                end
                STOP: begin
                    case (sccb_gen)
                        2'b00: begin
                            sioc_r   <= 1'b0;
                            siod_r_o <= 1'b0;
                        end
                        2'b01: begin
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b0;
                        end
                        2'b10: begin
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b1;
                        end
                        2'b11: begin
                            sioc_r   <= 1'b1;
                            siod_r_o <= 1'b1;
                        end
                    endcase
                    if (bit_end) begin
                        if (rw_r && !rd_phase_r) begin   // 읽기의 첫 STOP -> 다시 START
                            rd_phase_r <= 1'b1;
                            sccb_state <= START;
                        end else begin                   // 쓰기 끝 또는 읽기 두 번째 STOP
                            done       <= 1'b1;
                            sccb_state <= IDLE;
                        end
                    end
                end
                default: sccb_state <= IDLE;
            endcase
        end
    end
endmodule

