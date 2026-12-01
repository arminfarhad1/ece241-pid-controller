module rotator_full (clock, resetn, ready, tick, ld_done, hud_done, ld_start, hud_start, step, erase, mark_h, mark_v);

    input  clock, resetn;
    input  ready;
    input  tick;
    input  ld_done;
    input  hud_done;
    output ld_start;
    output hud_start;
    output step;
    output erase;
    output mark_h;
    output mark_v;

    // FSM states (one-hot)
    parameter S_INIT    = 10'b0000000001,
              S_DRAW    = 10'b0000000010,
              S_DRAW_H  = 10'b0000000100,
              S_DRAW_V  = 10'b0000001000,
              S_HUD     = 10'b0000010000,
              S_WAIT    = 10'b0000100000,
              S_ERASE   = 10'b0001000000,
              S_ERASE_H = 10'b0010000000,
              S_ERASE_V = 10'b0100000000,
              S_UPDATE  = 10'b1000000000;

    reg [9:0] state;
    reg pause;

    always @(posedge clock) begin
        if (!resetn)
            pause <= 1'b0;
        else
            pause <= ld_done && !pause;
    end

    wire done_ok = ld_done && !pause;

    always @(posedge clock) begin
        if (!resetn)
            state <= S_INIT;
        else begin
            case (state)
                S_INIT:    if (ready)    state <= S_DRAW;
                S_DRAW:    if (done_ok)  state <= S_DRAW_H;
                S_DRAW_H:  if (done_ok)  state <= S_DRAW_V;
                S_DRAW_V:  if (done_ok)  state <= S_HUD;
                S_HUD:     if (hud_done) state <= S_WAIT;
                S_WAIT:    if (tick)     state <= S_ERASE;
                S_ERASE:   if (done_ok)  state <= S_ERASE_H;
                S_ERASE_H: if (done_ok)  state <= S_ERASE_V;
                S_ERASE_V: if (done_ok)  state <= S_UPDATE;
                S_UPDATE:                state <= S_DRAW;
                default:                 state <= S_INIT;
            endcase
        end
    end

    wire drawing = (state == S_DRAW)  || (state == S_DRAW_H)  || (state == S_DRAW_V) ||
                   (state == S_ERASE) || (state == S_ERASE_H) || (state == S_ERASE_V);

    assign ld_start  = drawing && !pause;
    assign hud_start = (state == S_HUD);
    assign step      = (state == S_UPDATE);
    assign erase     = (state == S_ERASE)  || (state == S_ERASE_H) || (state == S_ERASE_V);
    assign mark_h    = (state == S_DRAW_H) || (state == S_ERASE_H);
    assign mark_v    = (state == S_DRAW_V) || (state == S_ERASE_V);

endmodule