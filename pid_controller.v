module pid_controller #(
    parameter signed [15:0] KP = 16'sd128, // 2.0 in Q10.6 (2.0 * 64)
    parameter signed [15:0] KI = 16'sd32,  // 0.5 in Q10.6 (0.5 * 64)
    parameter signed [15:0] KD = 16'sd32   // 0.5 in Q10.6 (0.5 * 64)
)(
    input wire clk,
    input wire resetn,
    input wire tick,
    input wire [8:0] target_angle,
    input wire signed [15:0] current_angle_q,
    output reg signed [15:0] control_out
);

    wire signed [15:0] DEG_180_Q = 16'sd11520; // 180 * 64
    wire signed [15:0] DEG_360_Q = 16'sd23040; // 360 * 64
    wire signed [31:0] INT_MAX   = 32'sd524288;
    localparam signed [31:0] OUT_MAX   = 32'sd32767;
    localparam signed [31:0] OUT_MIN   = -32'sd32767;

    wire signed [15:0] target_extended = target_angle;
    wire signed [15:0] target_q        = target_extended << 6;

    wire signed [15:0] raw_error = target_q - current_angle_q;
    reg  signed [15:0] error;
    always @(*) begin
        if (raw_error > DEG_180_Q)
            error = raw_error - DEG_360_Q;
        else if (raw_error < -DEG_180_Q)
            error = raw_error + DEG_360_Q;
        else
            error = raw_error;
    end

    wire signed [31:0] p_mult = KP * error;
    wire signed [31:0] p_term = p_mult >>> 6;

    reg  signed [31:0] integral_sum;
    wire signed [31:0] integral_next   = integral_sum + error;
    wire signed [31:0] integral_scaled = integral_sum >>> 6;
    wire signed [31:0] i_mult          = KI * integral_scaled;
    wire signed [31:0] i_term          = i_mult >>> 6;

    reg  signed [15:0] prev_error;
    wire signed [31:0] delta_error = error - prev_error;
    wire signed [31:0] d_term      = KD * delta_error;

    wire signed [31:0] pid_sum = p_term + i_term + d_term;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            integral_sum <= 32'sd0;
            control_out  <= 16'sd0;
            prev_error <= 16'sd0;
        end else if (tick) begin
            if (integral_next > INT_MAX)
                integral_sum <= INT_MAX;
            else if (integral_next < -INT_MAX)
                integral_sum <= -INT_MAX;
            else
                integral_sum <= integral_next;

            prev_error <= error;

            if (pid_sum > OUT_MAX)
                control_out <= 16'sd32767;
            else if (pid_sum < OUT_MIN)
                control_out <= -16'sd32767;
            else
                control_out <= pid_sum[15:0];
        end
    end

endmodule
