// rotator_full.v: the controller for the combined design.
// Every tick: erase the old line and marker, step to the new angle, draw the new line and marker.
module rotator_full (clock, resetn, ready, tick, ld_done, ld_start, step, erase, mark_h, mark_v);

    input clock, resetn;
    input ready;        // 1 when the VGA adapter has finished loading its background
    input tick;         // 1 for one cycle each time it is time to move
    input ld_done;      // 1 when line_drawer has finished a line
    output ld_start;    // tells line_drawer to draw
    output step;        // tells vga_demo to load the new angle and target
    output erase;       // 1 while anything is being drawn in black
    output mark_h;      // 1 while the horizontal part of the target marker is being drawn or erased
    output mark_v;      // 1 while the vertical part of the target marker is being drawn or erased

    // FSM states (one-hot)
    parameter S_INIT    = 9'b000000001,
              S_DRAW    = 9'b000000010,
              S_DRAW_H  = 9'b000000100,
              S_DRAW_V  = 9'b000001000,
              S_WAIT    = 9'b000010000,
              S_ERASE   = 9'b000100000,
              S_ERASE_H = 9'b001000000,
              S_ERASE_V = 9'b010000000,
              S_UPDATE  = 9'b100000000;

    reg [8:0] state;

    // line_drawer needs start to drop for one clock between two lines, so
    // pause is 1 for one clock after every ld_done and hides that old ld_done
    reg pause;

    always @(posedge clock)
    begin
        if (!resetn)
            pause <= 1'b0;
        else
            pause <= ld_done && !pause;
    end

    wire done_ok;
    assign done_ok = ld_done && !pause;

    always @(posedge clock)
    begin
        if (!resetn)
            state <= S_INIT;
        else
        begin
            case (state)
                S_INIT:    if (ready) state <= S_DRAW;
                S_DRAW:    if (done_ok) state <= S_DRAW_H;
                S_DRAW_H:  if (done_ok) state <= S_DRAW_V;
                S_DRAW_V:  if (done_ok) state <= S_WAIT;
                S_WAIT:    if (tick) state <= S_ERASE;
                S_ERASE:   if (done_ok) state <= S_ERASE_H;
                S_ERASE_H: if (done_ok) state <= S_ERASE_V;
                S_ERASE_V: if (done_ok) state <= S_UPDATE;
                S_UPDATE:  state <= S_DRAW;
                default:   state <= S_INIT;
            endcase
        end
    end

    wire drawing;
    assign drawing = (state == S_DRAW) || (state == S_DRAW_H) || (state == S_DRAW_V) ||
                     (state == S_ERASE) || (state == S_ERASE_H) || (state == S_ERASE_V);

    assign ld_start = drawing && !pause;
    assign step     = (state == S_UPDATE);
    assign erase    = (state == S_ERASE) || (state == S_ERASE_H) || (state == S_ERASE_V);
    assign mark_h   = (state == S_DRAW_H) || (state == S_ERASE_H);
    assign mark_v   = (state == S_DRAW_V) || (state == S_ERASE_V);

endmodule
