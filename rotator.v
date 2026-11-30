// rotator.v: the controller. Every tick: erase the old line, step the angle, draw the new line.
module rotator (clock, resetn, ready, tick, ld_done, ld_start, step, erase);

    input clock, resetn;
    input ready;        // 1 when the VGA adapter has finished loading its background
    input tick;         // 1 for one cycle each time it is time to move
    input ld_done;      // 1 when line_drawer has finished a line
    output ld_start;    // tells line_drawer to draw
    output step;        // tells angle_counter to add 1
    output erase;       // 1 while the line is being drawn in black

    // FSM states (one-hot)
    parameter S_INIT = 5'b00001, S_WAIT = 5'b00010, S_ERASE = 5'b00100, S_UPDATE = 5'b01000, S_DRAW = 5'b10000;

    reg [4:0] state;

    always @(posedge clock)
    begin
        if (!resetn)
            state <= S_INIT;
        else
        begin
            case (state)
                S_INIT:   if (ready) state <= S_DRAW;
                S_WAIT:   if (tick) state <= S_ERASE;
                S_ERASE:  if (ld_done) state <= S_UPDATE;
                S_UPDATE: state <= S_DRAW;
                S_DRAW:   if (ld_done) state <= S_WAIT;
                default:  state <= S_INIT;
            endcase
        end
    end

    assign ld_start = (state == S_ERASE) || (state == S_DRAW);
    assign step = (state == S_UPDATE);
    assign erase = (state == S_ERASE);

endmodule
