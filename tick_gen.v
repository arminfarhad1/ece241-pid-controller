module tick_gen (clock, resetn, rate, tick);

    parameter MAX = 833333;         // 50,000,000 / 60 = about 60 ticks per second when rate is 1

    input clock, resetn;
    input [4:0] rate;               // 1 = normal speed, 2 = twice as fast, ... 16 = sixteen times as fast
    output reg tick;

    reg [25:0] count;               // 26 bits so we can count up to 25,000,000 for testing

    // instead of adding 1 each clock, add rate. A bigger rate reaches MAX sooner, so ticks come faster.
    wire [26:0] next_count;
    assign next_count = count + rate;

    always @(posedge clock)
    begin
        if (!resetn)
        begin
            count <= 26'd0;
            tick <= 1'b0;
        end
        else
        begin
            if (next_count >= MAX)
            begin
                count <= next_count - MAX;      // keep the leftover so the speed stays exact
                tick <= 1'b1;
            end
            else
            begin
                count <= next_count;
                tick <= 1'b0;
            end
        end
    end

endmodule
