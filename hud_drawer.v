module hud_drawer (
    input  wire       clock,
    input  wire       resetn,
    input  wire       start,
    input  wire [3:0] t_hund, t_tens, t_ones,
    input  wire [3:0] a_hund, a_tens, a_ones,
    input  wire [1:0] speed_idx,
    input  wire       locked,
    output wire [7:0] x,
    output wire [6:0] y,
    output wire [2:0] color,
    output wire       write,
    output wire       done
);

    localparam IDLE   = 2'd0,
               DRAW   = 2'd1,
               FINISH = 2'd2;

    reg [1:0] state;
    reg [3:0] char_idx;  // 0..13 (14 total characters)
    reg [1:0] px;        // 0..2 (3px wide)
    reg [2:0] py;        // 0..4 (5px tall)
    reg [3:0] pix_idx;   // 0..14 (bit offset in 15-bit glyph)

    always @(posedge clock) begin
        if (!resetn) begin
            state    <= IDLE;
            char_idx <= 4'd0;
            px       <= 2'd0;
            py       <= 3'd0;
            pix_idx  <= 4'd0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        char_idx <= 4'd0;
                        px       <= 2'd0;
                        py       <= 3'd0;
                        pix_idx  <= 4'd0;
                        state    <= DRAW;
                    end
                end

                DRAW: begin
                    if (px == 2'd2) begin
                        px <= 2'd0;
                        if (py == 3'd4) begin
                            py      <= 3'd0;
                            pix_idx <= 4'd0;
                            if (char_idx == 4'd13)
                                state <= FINISH;
                            else
                                char_idx <= char_idx + 4'd1;
                        end else begin
                            py      <= py + 3'd1;
                            pix_idx <= pix_idx + 4'd1;
                        end
                    end else begin
                        px      <= px + 2'd1;
                        pix_idx <= pix_idx + 4'd1;
                    end
                end

                FINISH: begin
                    if (!start)
                        state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

    // Character codes: 0..9 = digits, 10=T, 11=A, 12=X, 13=:, 14=.
    reg [3:0] char_code;
    reg [7:0] base_x;
    reg [6:0] base_y;
    reg [2:0] fg_color;

    reg [3:0] spd_whole, spd_frac;
    always @(*) begin
        case (speed_idx)
            2'd0: begin spd_whole = 4'd0; spd_frac = 4'd5; end // 0.5X
            2'd1: begin spd_whole = 4'd1; spd_frac = 4'd0; end // 1.0X
            2'd2: begin spd_whole = 4'd2; spd_frac = 4'd0; end // 2.0X
            2'd3: begin spd_whole = 4'd4; spd_frac = 4'd0; end // 4.0X
        endcase
    end

    always @(*) begin
        // Default values
        char_code = 4'd0;
        base_x    = 8'd0;
        base_y    = 7'd3;
        fg_color  = 3'b111;

        case (char_idx)
            // Row 1 Top-Left: "T:090" (Cyan)
            4'd0:  begin char_code = 4'd10;     base_x = 8'd2;   base_y = 7'd3;  fg_color = 3'b011; end
            4'd1:  begin char_code = 4'd13;     base_x = 8'd6;   base_y = 7'd3;  fg_color = 3'b011; end
            4'd2:  begin char_code = t_hund;    base_x = 8'd10;  base_y = 7'd3;  fg_color = 3'b011; end
            4'd3:  begin char_code = t_tens;    base_x = 8'd14;  base_y = 7'd3;  fg_color = 3'b011; end
            4'd4:  begin char_code = t_ones;    base_x = 8'd18;  base_y = 7'd3;  fg_color = 3'b011; end

            // Row 2 Top-Left: "A:045" (Green when locked, White otherwise)
            4'd5:  begin char_code = 4'd11;     base_x = 8'd2;   base_y = 7'd10; fg_color = locked ? 3'b010 : 3'b111; end
            4'd6:  begin char_code = 4'd13;     base_x = 8'd6;   base_y = 7'd10; fg_color = locked ? 3'b010 : 3'b111; end
            4'd7:  begin char_code = a_hund;    base_x = 8'd10;  base_y = 7'd10; fg_color = locked ? 3'b010 : 3'b111; end
            4'd8:  begin char_code = a_tens;    base_x = 8'd14;  base_y = 7'd10; fg_color = locked ? 3'b010 : 3'b111; end
            4'd9:  begin char_code = a_ones;    base_x = 8'd18;  base_y = 7'd10; fg_color = locked ? 3'b010 : 3'b111; end

            // Row 1 Top-Right: "1.0X" (Yellow)
            4'd10: begin char_code = spd_whole; base_x = 8'd141; base_y = 7'd3;  fg_color = 3'b110; end
            4'd11: begin char_code = 4'd14;     base_x = 8'd145; base_y = 7'd3;  fg_color = 3'b110; end
            4'd12: begin char_code = spd_frac;  base_x = 8'd149; base_y = 7'd3;  fg_color = 3'b110; end
            4'd13: begin char_code = 4'd12;     base_x = 8'd153; base_y = 7'd3;  fg_color = 3'b110; end
            default: ;
        endcase
    end

    // 3x5 Font ROM (row-major, MSB = top-left pixel)
    reg [14:0] bitmap;
    always @(*) begin
        case (char_code)
            4'd0:  bitmap = 15'b111_101_101_101_111; // 0
            4'd1:  bitmap = 15'b010_110_010_010_111; // 1
            4'd2:  bitmap = 15'b111_001_111_100_111; // 2
            4'd3:  bitmap = 15'b111_001_111_001_111; // 3
            4'd4:  bitmap = 15'b101_101_111_001_001; // 4
            4'd5:  bitmap = 15'b111_100_111_001_111; // 5
            4'd6:  bitmap = 15'b111_100_111_101_111; // 6
            4'd7:  bitmap = 15'b111_001_001_001_001; // 7
            4'd8:  bitmap = 15'b111_101_111_101_111; // 8
            4'd9:  bitmap = 15'b111_101_111_001_111; // 9
            4'd10: bitmap = 15'b111_010_010_010_010; // T
            4'd11: bitmap = 15'b010_101_111_101_101; // A
            4'd12: bitmap = 15'b101_101_010_101_101; // X
            4'd13: bitmap = 15'b000_010_000_010_000; // :
            4'd14: bitmap = 15'b000_000_000_000_010; // .
            default: bitmap = 15'b000_000_000_000_000;
        endcase
    end

    wire pixel_on = bitmap[4'd14 - pix_idx];

    assign x     = base_x + {6'd0, px};
    assign y     = base_y + {4'd0, py};
    assign color = pixel_on ? fg_color : 3'b000;
    assign write = (state == DRAW);
    assign done  = (state == FINISH);

endmodule