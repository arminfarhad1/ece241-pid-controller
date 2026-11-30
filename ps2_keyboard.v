module ps2_keyboard(
    input wire clk,
    input wire resetn,
    input wire ps2_clk,
    input wire ps2_dat,
    output reg [7:0] scan_code,
    output reg key_valid
);

// Part 1: Synchronizing PS2 Clk and Global Clk

reg [2:0] ps2_clk_sync;
reg [1:0] ps2_dat_sync;

always @(posedge clk or negedge resetn) begin
    if (!resetn) begin
        ps2_clk_sync <= 3'b111;
        ps2_dat_sync <= 2'b11;
    end else begin
        ps2_clk_sync[0] <= ps2_clk;
        ps2_clk_sync[1] <= ps2_clk_sync[0];
        ps2_clk_sync[2] <= ps2_clk_sync[1];
        ps2_dat_sync[0] <= ps2_dat;
        ps2_dat_sync[1] <= ps2_dat_sync[0];
    end
end

wire ps2_negedge = (ps2_clk_sync[2:1] == 2'b10);
wire clean_dat = ps2_dat_sync[1];

// Part 2: Accessing 11 bit data

reg [3:0] bit_count;
reg [10:0] dat_shift_reg;
reg frame_done;

always @(posedge clk or negedge resetn) begin
    if (!resetn) begin
        bit_count <= 4'd0;
        dat_shift_reg <= 11'd0;
        frame_done <= 1'b0;
    end else begin
        frame_done <= 1'b0;

        if (ps2_negedge) begin
            dat_shift_reg[10] <= clean_dat;
            dat_shift_reg[9:0] <= dat_shift_reg[10:1];

            if (bit_count == 4'd10) begin
                bit_count <= 4'd0;
                frame_done <= 1'b1;
            end else begin
                bit_count <= bit_count + 4'd1;
            end
        end
    end
end

wire start_bit = dat_shift_reg[0];
wire [7:0] byte_val = dat_shift_reg[8:1];
wire parity_bit = dat_shift_reg[9];
wire stop_bit = dat_shift_reg[10];

wire odd_valid = ^(dat_shift_reg[9:1]);
wire frame_valid = (start_bit == 1'b0) && (stop_bit == 1'b1) && (odd_valid == 1'b1);

// Part 3: Parsing through bytes

reg break_flag;

always @(posedge clk or negedge resetn) begin
    if (!resetn) begin
        scan_code <= 8'd0;
        key_valid <= 1'b0;
        break_flag <= 1'b0;
    end else begin
        key_valid <= 1'b0;

        if (frame_valid && frame_done) begin
            if (byte_val == 8'hF0) begin
                break_flag <= 1'b1;
            end else if (byte_val == 8'hE0) begin
                break_flag <= break_flag;
            end else if (break_flag) begin
                break_flag <= 1'b0;
            end else begin
                scan_code <= byte_val;
                key_valid <= 1'b1;
            end
        end
    end
end

endmodule
