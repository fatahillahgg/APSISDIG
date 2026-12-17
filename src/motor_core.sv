// Inti digital (FPGA dan ASIC): Control FSM + PWM Generator + arah
module motor_core #(
    parameter int PERIOD     = 2500,
    parameter int RAMP_TICKS = 500_000,
    parameter int DEAD_TICKS = 50_000
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       run,
    input  logic       dir_req,
    input  logic [6:0] speed,
    output logic       pwm,
    output logic       dir,
    output logic [6:0] duty,
    output logic [2:0] state
);
    motor_fsm #(.RAMP_TICKS(RAMP_TICKS), .DEAD_TICKS(DEAD_TICKS)) u_fsm (
        .clk(clk), .rst_n(rst_n), .run(run), .dir_req(dir_req),
        .target(speed), .duty(duty), .dir(dir), .state_o(state));

    pwm_core #(.PERIOD(PERIOD)) u_pwm (
        .clk(clk), .rst_n(rst_n), .en(1'b1), .duty(duty), .pwm_out(pwm));
endmodule
