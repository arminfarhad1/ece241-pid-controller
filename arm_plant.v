module arm_plant (
    input  wire               clk,
    input  wire               resetn,
    input  wire               tick,
    input  wire signed [15:0] control_in,
    output wire signed [15:0] current_angle_q,
    output wire        [8:0]  current_angle
);

    localparam signed [31:0] DEG_360_Q12 = 32'sd1474560;

    reg signed [31:0] velocity_q12;
    reg signed [31:0] angle_q12;

    wire signed [31:0] vel_q6 = velocity_q12 >>> 6;
    wire signed [31:0] accel_q6   = control_in - vel_q6;
    wire signed [31:0] angle_next = angle_q12 + vel_q6;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            velocity_q12 <= 32'sd0;
            angle_q12    <= 32'sd0;
        end else if (tick) begin
            velocity_q12 <= velocity_q12 + accel_q6;

            if (angle_next >= DEG_360_Q12)
                angle_q12 <= angle_next - DEG_360_Q12;
            else if (angle_next < 32'sd0)
                angle_q12 <= angle_next + DEG_360_Q12;
            else
                angle_q12 <= angle_next;
        end
    end

    assign current_angle_q = angle_q12[21:6];
    assign current_angle   = angle_q12[20:12];

endmodule