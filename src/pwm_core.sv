// PWM inti, bebas IP vendor. Default: clock 50 MHz -> PWM 20 kHz.
module pwm_core #(
    parameter int PERIOD = 2500            // clock per periode PWM (kelipatan 100)
) (
    input  logic       clk,
    input  logic       rst_n,              // reset sinkron, aktif rendah
    input  logic       en,
    input  logic [6:0] duty,               // 0..100 (%), di atas 100 dianggap 100
    output logic       pwm_out
);
    localparam int W    = $clog2(PERIOD + 1);
    localparam int STEP = PERIOD / 100;

    logic [W-1:0] cnt;
    logic [W-1:0] thr;                     // ambang aktif pada periode ini
    logic [6:0]   duty_sat;

    assign duty_sat = (duty > 7'd100) ? 7'd100 : duty;

    // duty baru hanya diambil di akhir periode, supaya tidak ada glitch
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            cnt <= '0;
            thr <= '0;
        end else if (cnt == W'(PERIOD - 1)) begin
            cnt <= '0;
            thr <= W'(duty_sat * STEP);
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

    assign pwm_out = en && (cnt < thr);
endmodule
