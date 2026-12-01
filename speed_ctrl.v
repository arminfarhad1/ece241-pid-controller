module speed_ctrl (
    input  wire       clock,
    input  wire       resetn,
    input  wire [7:0] scan_code,
    input  wire       key_valid,
    output reg  [1:0] speed_idx,   // 0=0.5x, 1=1.0x, 2=2.0x, 3=4.0x
    output reg  [4:0] speed_rate   // 1, 2, 4, 8 for tick_gen (TICK_MAX = 1666666)
);

    always @(posedge clock) begin
        if (!resetn)
            speed_idx <= 2'd1;     // Default: 1.0x (60 Hz)
        else if (key_valid) begin
            case (scan_code)
                8'h1C: begin       // 'A': slower
                    if (speed_idx > 2'd0)
                        speed_idx <= speed_idx - 2'd1;
                end
                8'h23: begin       // 'D': faster
                    if (speed_idx < 2'd3)
                        speed_idx <= speed_idx + 2'd1;
                end
                default: speed_idx <= speed_idx;
            endcase
        end
    end

    always @(*) begin
        case (speed_idx)
            2'd0: speed_rate = 5'd1; // 0.5x (30 Hz)
            2'd1: speed_rate = 5'd2; // 1.0x (60 Hz)
            2'd2: speed_rate = 5'd4; // 2.0x (120 Hz)
            2'd3: speed_rate = 5'd8; // 4.0x (240 Hz)
        endcase
    end

endmodule