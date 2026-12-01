module vga_demo (CLOCK_50, KEY, PS2_CLK, PS2_DAT,
                 VGA_R, VGA_G, VGA_B, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);

    parameter RESOLUTION  = "160x120";
    parameter COLOR_DEPTH = 3;
    parameter TICK_MAX    = 1666666;    // 30 Hz when rate=1 (0.5x), 60 Hz when rate=2 (1.0x)

    input        CLOCK_50;
    input  [3:0] KEY;
    input        PS2_CLK;
    input        PS2_DAT;
    output [7:0] VGA_R;
    output [7:0] VGA_G;
    output [7:0] VGA_B;
    output       VGA_HS;
    output       VGA_VS;
    output       VGA_BLANK_N;
    output       VGA_SYNC_N;
    output       VGA_CLK;

    wire step, erase, ld_start, hud_start;
    wire mark_h, mark_v;

    // ---------- PS/2 Keyboard: Target Angle + Speed Control ----------
    wire [7:0] scan_code;
    wire       key_valid;
    ps2_keyboard KB (CLOCK_50, KEY[0], PS2_CLK, PS2_DAT, scan_code, key_valid);

    wire [8:0] target_angle;
    angle_target TA (CLOCK_50, KEY[0], scan_code, key_valid, target_angle);

    wire [1:0] speed_idx;
    wire [4:0] speed_rate;
    speed_ctrl SC (CLOCK_50, KEY[0], scan_code, key_valid, speed_idx, speed_rate);

    // ---------- Tick Generator (0.5x, 1.0x, 2.0x, 4.0x) ----------
    wire tick;
    tick_gen T (CLOCK_50, KEY[0], speed_rate, tick);
    defparam T.MAX = TICK_MAX;

    // ---------- PID Controller & Arm Plant ----------
    wire signed [15:0] control_out, current_angle_q;
    wire        [8:0]  current_angle;

    pid_controller PID   (CLOCK_50, KEY[0], tick, target_angle, current_angle_q, control_out);
    arm_plant      PLANT (CLOCK_50, KEY[0], tick, control_out, current_angle_q, current_angle);

    // Round current angle to nearest whole degree
    wire signed [15:0] rounded_q  = current_angle_q + 16'sd32;
    wire        [9:0]  rounded_10 = rounded_q[15:6];
    reg         [8:0]  rounded_angle;
    always @(*) begin
        if (rounded_10 >= 10'd360)
            rounded_angle = rounded_10 - 10'd360;
        else
            rounded_angle = rounded_10;
    end

    reg [8:0] aim;
    reg [8:0] taim;
    always @(posedge CLOCK_50) begin
        if (!KEY[0]) begin
            aim  <= 9'd0;
            taim <= 9'd0;
        end else if (step) begin
            aim  <= rounded_angle;
            taim <= target_angle;
        end
    end

    // Decimal digits for on-screen HUD
    wire [3:0] a_hund, a_tens, a_ones;
    wire [3:0] t_hund, t_tens, t_ones;
    bin2dec DA (aim,  a_hund, a_tens, a_ones);
    bin2dec DT (taim, t_hund, t_tens, t_ones);

    // ---------- Trig Lookup for Arm & Target Crosshair ----------
    reg [8:0] cos_addr;
    always @(*) begin
        if (aim >= 9'd270) cos_addr = aim - 9'd270;
        else               cos_addr = aim + 9'd90;
    end

    wire signed [7:0] sin_val, cos_val;
    sin_rom S (aim, sin_val);
    sin_rom C (cos_addr, cos_val);

    wire signed [9:0] end_x = 10'sd80 + cos_val;
    wire signed [9:0] end_y = 10'sd60 - sin_val;

    reg [8:0] tcos_addr;
    always @(*) begin
        if (taim >= 9'd270) tcos_addr = taim - 9'd270;
        else                tcos_addr = taim + 9'd90;
    end

    wire signed [7:0] tsin_val, tcos_val;
    sin_rom TS (taim, tsin_val);
    sin_rom TC (tcos_addr, tcos_val);

    wire signed [9:0] mark_x = 10'sd80 + tcos_val;
    wire signed [9:0] mark_y = 10'sd60 - tsin_val;

    // ---------- Lock-on Detection (within 2 degrees) ----------
    reg [8:0] gap;
    reg       locked;
    always @(*) begin
        if (aim >= taim) gap = aim - taim;
        else             gap = taim - aim;

        if (gap > 9'd180)
            gap = 9'd360 - gap;

        locked = (gap <= 9'd2);
    end

    // ---------- Drawing FSM, Line Drawer, and HUD Drawer ----------
    wire [7:0] ld_x, hud_x;
    wire [6:0] ld_y, hud_y;
    wire [2:0] hud_color;
    wire       ld_write, ld_done;
    wire       hud_write, hud_done;

    rotator_full R (
        .clock(CLOCK_50),
        .resetn(KEY[0]),
        .ready(1'b1),
        .tick(tick),
        .ld_done(ld_done),
        .hud_done(hud_done),
        .ld_start(ld_start),
        .hud_start(hud_start),
        .step(step),
        .erase(erase),
        .mark_h(mark_h),
        .mark_v(mark_v)
    );

    reg [7:0] lx0, lx1;
    reg [6:0] ly0, ly1;
    always @(*) begin
        if (mark_h) begin
            lx0 = mark_x[7:0] - 8'd2; ly0 = mark_y[6:0];
            lx1 = mark_x[7:0] + 8'd2; ly1 = mark_y[6:0];
        end else if (mark_v) begin
            lx0 = mark_x[7:0]; ly0 = mark_y[6:0] - 7'd2;
            lx1 = mark_x[7:0]; ly1 = mark_y[6:0] + 7'd2;
        end else begin
            lx0 = 8'd80;       ly0 = 7'd60;
            lx1 = end_x[7:0];  ly1 = end_y[6:0];
        end
    end

    line_drawer L (
        .clock(CLOCK_50),
        .resetn(KEY[0]),
        .start(ld_start),
        .x0(lx0), .y0(ly0),
        .x1(lx1), .y1(ly1),
        .x(ld_x), .y(ld_y),
        .write(ld_write),
        .done(ld_done)
    );

    reg [2:0] line_color;
    always @(*) begin
        if (erase)                 line_color = 3'b000;
        else if (mark_h || mark_v) line_color = 3'b001;
        else if (locked)           line_color = 3'b010;
        else                       line_color = 3'b111;
    end

    hud_drawer HUD (
        .clock(CLOCK_50),
        .resetn(KEY[0]),
        .start(hud_start),
        .t_hund(t_hund), .t_tens(t_tens), .t_ones(t_ones),
        .a_hund(a_hund), .a_tens(a_tens), .a_ones(a_ones),
        .speed_idx(speed_idx),
        .locked(locked),
        .x(hud_x), .y(hud_y),
        .color(hud_color),
        .write(hud_write),
        .done(hud_done)
    );

    // Mux VGA bus between HUD and Line Drawer
    wire [7:0] vga_x     = hud_write ? hud_x     : ld_x;
    wire [6:0] vga_y     = hud_write ? hud_y     : ld_y;
    wire [2:0] vga_color = hud_write ? hud_color : line_color;
    wire       vga_write = hud_write | ld_write;

    vga_adapter VGA (
        .resetn(KEY[0]),
        .clock(CLOCK_50),
        .color(vga_color),
        .x(vga_x),
        .y(vga_y),
        .write(vga_write),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N),
        .VGA_CLK(VGA_CLK)
    );
    defparam VGA.RESOLUTION       = RESOLUTION;
    defparam VGA.COLOR_DEPTH      = COLOR_DEPTH;
    defparam VGA.BACKGROUND_IMAGE = "./MIF/black.mif";

endmodule