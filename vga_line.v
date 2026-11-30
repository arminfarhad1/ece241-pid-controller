module vga_demo (CLOCK_50, SW, KEY, LEDR, HEX2, HEX1, HEX0, PS2_CLK, PS2_DAT,
                 VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);

    parameter RESOLUTION = "160x120";
    parameter COLOR_DEPTH = 3;
    parameter TICK_MAX = 833333;        // about 60 ticks per second on the real board

    input CLOCK_50;
    input [9:0] SW;
    input [3:0] KEY;
    input PS2_CLK;
    input PS2_DAT;
    output [9:0] LEDR;
    output [6:0] HEX2, HEX1, HEX0;
    output [7:0] VGA_R;
    output [7:0] VGA_G;
    output [7:0] VGA_B;
    output VGA_HS;
    output VGA_VS;
    output VGA_BLANK_N;
    output VGA_SYNC_N;
    output VGA_CLK;

    assign LEDR[9] = 1'b0;

    wire step, erase, ld_start;         // signals that come from the rotator
    wire mark_h, mark_v;                // which part of the target marker is being drawn

    // ---------- speed-up dial: SW[7:4] (the opposite of the slow-motion dial below) ----------
    // every switch that is up makes the tick faster: SW[4] adds 1, SW[5] adds 2, SW[6] adds 4, SW[7] adds 8.
    // all four down = normal speed (1x). SW[7] alone = 9x faster. all four up = 16x faster (fastest).
    wire [3:0] fast_dial;
    assign fast_dial = SW[7:4];                     // SW[7] is the biggest step
    wire [4:0] speed_factor;
    assign speed_factor = 5'd1 + fast_dial;

    wire tick_fast;
    tick_gen T (CLOCK_50, KEY[0], speed_factor, tick_fast);
    defparam T.MAX = TICK_MAX;

    // ---------- slow motion dial: SW[3:0] ----------
    // every switch that is up adds more slow-down: SW[0] adds 1, SW[1] adds 2, SW[2] adds 4, SW[3] adds 8.
    // all switches down = normal speed (1x). SW[3] alone = 9x slower. all four up = 16x slower (slowest).
    wire [3:0] dial;
    assign dial = SW[3:0];                          // SW[3] is the biggest step
    wire [4:0] slow_factor;
    assign slow_factor = 5'd1 + dial;

    // count the fast ticks. After slow_factor of them, let one tick through.
    reg [4:0] slow_count;
    wire tick;                          // the tick that the rotator, PID and arm all use
    assign tick = tick_fast && (slow_count >= slow_factor - 5'd1);

    always @(posedge CLOCK_50)
    begin
        if (!KEY[0])
            slow_count <= 5'd0;
        else if (tick_fast)
        begin
            if (slow_count >= slow_factor - 5'd1)
                slow_count <= 5'd0;
            else
                slow_count <= slow_count + 5'd1;
        end
    end

    // ---------- the keyboard side ----------
    wire [7:0] scan_code;
    wire key_valid;
    ps2_keyboard KB (CLOCK_50, KEY[0], PS2_CLK, PS2_DAT, scan_code, key_valid);

    wire [8:0] target_angle;
    angle_target TA (CLOCK_50, KEY[0], scan_code, key_valid, target_angle);

    // ---------- the motion side ----------
    wire signed [15:0] control_out, current_angle_q;
    wire [8:0] current_angle;

    pid_controller PID (CLOCK_50, KEY[0], tick, target_angle, current_angle_q, control_out);
    arm_plant PLANT (CLOCK_50, KEY[0], tick, control_out, current_angle_q, current_angle);

    // round the plant's angle to the nearest whole degree (just cutting it off would show 44 for 44.9)
    wire signed [15:0] rounded_q;
    assign rounded_q = current_angle_q + 16'sd32;      // + half a degree (0.5 * 64)
    wire [9:0] rounded_10;
    assign rounded_10 = rounded_q[15:6];
    reg [8:0] rounded_angle;
    always @(*)
    begin
        if (rounded_10 >= 10'd360)
            rounded_angle = rounded_10 - 10'd360;      // 359.6 rounds to 360, which is 0
        else
            rounded_angle = rounded_10;
    end

    // aim is the angle the line is drawn at. It only changes when the rotator says step,
    // which is after the old line has been erased
    reg [8:0] aim;
    reg [8:0] taim;                     // the target angle, held the same way so the marker erases cleanly
    always @(posedge CLOCK_50)
    begin
        if (!KEY[0])
        begin
            aim <= 9'd0;
            taim <= 9'd0;
        end
        else if (step)
        begin
            aim <= rounded_angle;
            taim <= target_angle;
        end
    end

    assign LEDR[8:0] = target_angle;    // the angle that was asked for

    wire [3:0] ones, tens, hundreds;    // the angle the line is at, as decimal digits
    bin2dec D (aim, hundreds, tens, ones);

    hex7seg H0 (ones, HEX0);
    hex7seg H1 (tens, HEX1);
    hex7seg H2 (hundreds, HEX2);

    reg [8:0] cos_addr;                 // cos(a) = sin(a + 90)
    always @(*)
    begin
        if (aim >= 9'd270)
            cos_addr = aim - 9'd270;
        else
            cos_addr = aim + 9'd90;
    end

    wire signed [7:0] sin_val, cos_val;
    sin_rom S (aim, sin_val);
    sin_rom C (cos_addr, cos_val);

    wire signed [9:0] end_x, end_y;
    assign end_x = 10'sd80 + cos_val;   // centre x + 50 * cos
    assign end_y = 10'sd60 - sin_val;   // centre y - 50 * sin (y counts DOWN, so minus)

    // the same thing for the target angle: where the blue marker goes
    reg [8:0] tcos_addr;
    always @(*)
    begin
        if (taim >= 9'd270)
            tcos_addr = taim - 9'd270;
        else
            tcos_addr = taim + 9'd90;
    end

    wire signed [7:0] tsin_val, tcos_val;
    sin_rom TS (taim, tsin_val);
    sin_rom TC (tcos_addr, tcos_val);

    wire signed [9:0] mark_x, mark_y;
    assign mark_x = 10'sd80 + tcos_val;
    assign mark_y = 10'sd60 - tsin_val;

    wire [7:0] xc;
    wire [6:0] yc;
    wire draw_write, line_done;

    wire adapter_ready;                 // the board adapter has no ready signal, so tie it to 1
    assign adapter_ready = 1'b1;
    rotator_full R (CLOCK_50, KEY[0], adapter_ready, tick, line_done, ld_start, step, erase, mark_h, mark_v);

    // what line_drawer is asked to draw: the main line, or one of the two marker strokes
    reg [7:0] lx0, lx1;
    reg [6:0] ly0, ly1;
    always @(*)
    begin
        if (mark_h)
        begin
            lx0 = mark_x[7:0] - 8'd2;
            ly0 = mark_y[6:0];
            lx1 = mark_x[7:0] + 8'd2;
            ly1 = mark_y[6:0];
        end
        else if (mark_v)
        begin
            lx0 = mark_x[7:0];
            ly0 = mark_y[6:0] - 7'd2;
            lx1 = mark_x[7:0];
            ly1 = mark_y[6:0] + 7'd2;
        end
        else
        begin
            lx0 = 8'd80;
            ly0 = 7'd60;
            lx1 = end_x[7:0];
            ly1 = end_y[6:0];
        end
    end

    line_drawer L (
        .clock(CLOCK_50),
        .resetn(KEY[0]),
        .start(ld_start),
        .x0(lx0),
        .y0(ly0),
        .x1(lx1),
        .y1(ly1),
        .x(xc),
        .y(yc),
        .write(draw_write),
        .done(line_done));

    // lock-on: is the line within 2 degrees of the target? (the short way round the circle)
    reg [8:0] gap;
    reg locked;
    always @(*)
    begin
        if (aim >= taim)
            gap = aim - taim;
        else
            gap = taim - aim;

        if (gap > 9'd180)
            gap = 9'd360 - gap;

        if (gap <= 9'd2)
            locked = 1'b1;
        else
            locked = 1'b0;
    end

    // the colour: black while erasing, blue for the target marker, green when locked on, white otherwise
    reg [2:0] line_color;
    always @(*)
    begin
        if (erase)
            line_color = 3'b000;
        else if (mark_h || mark_v)
            line_color = 3'b001;
        else if (locked)
            line_color = 3'b010;
        else
            line_color = 3'b111;
    end

    // the provided VGA adapter (board version)
    vga_adapter VGA (
        .resetn(KEY[0]),
        .clock(CLOCK_50),
        .color(line_color),
        .x(xc),
        .y(yc),
        .write(draw_write),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N),
        .VGA_CLK(VGA_CLK));
        defparam VGA.RESOLUTION = RESOLUTION;
        defparam VGA.COLOR_DEPTH = COLOR_DEPTH;
        defparam VGA.BACKGROUND_IMAGE = "./MIF/black.mif";

endmodule
