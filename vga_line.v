module vga_demo (CLOCK_50, SW, KEY, LEDR, HEX2, HEX1, HEX0, VGA_X, VGA_Y, VGA_COLOR, plot);

    parameter RESOLUTION = "160x120";
    parameter COLOR_DEPTH = 3;
    parameter TICK_MAX = 500;        

    input CLOCK_50;
    input [9:0] SW;
    input [3:0] KEY;
    output [9:0] LEDR;
    output [6:0] HEX2, HEX1, HEX0;
    output [7:0] VGA_X;
    output [6:0] VGA_Y;
    output [23:0] VGA_COLOR;
    output plot;

    wire VGA_SYNC;

    assign LEDR[9] = VGA_SYNC;

    wire step, erase, ld_start;        

    wire tick;
    tick_gen T (CLOCK_50, KEY[0], tick);
    defparam T.MAX = TICK_MAX;

    wire [8:0] angle;
    wire [3:0] ones, tens, hundreds;
    angle_counter A (CLOCK_50, KEY[0], step, angle, ones, tens, hundreds);

    assign LEDR[8:0] = angle;

    hex7seg H0 (ones, HEX0);
    hex7seg H1 (tens, HEX1);
    hex7seg H2 (hundreds, HEX2);

    wire [8:0] aim;
    assign aim = angle;

    reg [8:0] cos_addr;                 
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
    assign end_x = 10'sd80 + cos_val;  
    assign end_y = 10'sd60 - sin_val; 

    wire [7:0] xc;
    wire [6:0] yc;
    wire draw_write, line_done;

    rotator R (CLOCK_50, KEY[0], VGA_SYNC, tick, line_done, ld_start, step, erase);

    line_drawer L (
        .clock(CLOCK_50),
        .resetn(KEY[0]),
        .start(ld_start),
        .x0(8'd80),
        .y0(7'd60),
        .x1(end_x[7:0]),
        .y1(end_y[6:0]),
        .x(xc),
        .y(yc),
        .write(draw_write),
        .done(line_done));

    reg [2:0] line_color;
    always @(*)
    begin
        if (erase)
            line_color = 3'b000;
        else
            line_color = 3'b111;
    end

    `define VGA_MEMORY
    vga_adapter VGA (
        .resetn(KEY[0]),
        .clock(CLOCK_50),
        .color(line_color),
        .x(xc),
        .y(yc),
        .write(draw_write),
        .VGA_X(VGA_X),
        .VGA_Y(VGA_Y),
        .VGA_COLOR(VGA_COLOR),
        .VGA_SYNC(VGA_SYNC),
        .plot(plot));
        defparam VGA.RESOLUTION = RESOLUTION;
        defparam VGA.COLOR_DEPTH = COLOR_DEPTH;
        defparam VGA.BACKGROUND_IMAGE = "./MIF/black.mif";

endmodule



