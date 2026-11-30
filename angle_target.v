// angle_target.v: turns key presses into a target angle (0 to 359)
module angle_target (clock, resetn, scan_code, key_valid, target_angle);

    input clock, resetn;
    input [7:0] scan_code;      // the key that was pressed
    input key_valid;            // 1 for one cycle when a new key was pressed
    output reg [8:0] target_angle;

    always @(posedge clock)
    begin
        if (!resetn)
            target_angle <= 9'd0;
        else if (key_valid)
        begin
            case (scan_code)
                8'h1D:                  // W: +5 degrees, wraps from 355 and up back around
                begin
                    if (target_angle >= 9'd355)
                        target_angle <= target_angle - 9'd355;
                    else
                        target_angle <= target_angle + 9'd5;
                end
                8'h1B:                  // S: -5 degrees, wraps below 5 back around
                begin
                    if (target_angle < 9'd5)
                        target_angle <= target_angle + 9'd355;
                    else
                        target_angle <= target_angle - 9'd5;
                end
                8'h29: target_angle <= 9'd0;    // Space: 0 degrees
                8'h16: target_angle <= 9'd30;   // 1: 30 degrees
                8'h1E: target_angle <= 9'd45;   // 2: 45 degrees
                8'h26: target_angle <= 9'd60;   // 3: 60 degrees
                8'h25: target_angle <= 9'd90;   // 4: 90 degrees
                default: target_angle <= target_angle;
            endcase
        end
    end

endmodule
