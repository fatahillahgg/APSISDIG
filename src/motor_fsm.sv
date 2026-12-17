// Pengatur motor: soft-start, pengereman bertahap, dan dead-time ganti arah
module motor_fsm #(
    parameter int RAMP_TICKS = 500_000,    // 10 ms per 1% pada 50 MHz
    parameter int DEAD_TICKS = 50_000      // 1 ms
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       run,                // 1 = motor jalan
    input  logic       dir_req,            // arah yang diminta
    input  logic [6:0] target,             // kecepatan 0..100 (%)
    output logic [6:0] duty,               // ke pwm_core
    output logic       dir,                // ke driver H-bridge
    output logic [2:0] state_o             // untuk LED / debug
);
    typedef enum logic [2:0] {IDLE, RAMP, RUN, BRAKE, DEADTIME} state_t;
    state_t state, next;

    localparam int MAXT = (RAMP_TICKS > DEAD_TICKS) ? RAMP_TICKS : DEAD_TICKS;
    localparam int W    = $clog2(MAXT + 1);
    logic [W-1:0] timer;

    logic [6:0] tgt;
    logic       stop_req, step, dead_done;

    assign tgt       = !run ? 7'd0 : (target > 7'd100) ? 7'd100 : target;
    assign stop_req  = !run || (dir_req != dir);
    assign step      = (timer == W'(RAMP_TICKS - 1));
    assign dead_done = (timer == W'(DEAD_TICKS - 1));
    assign state_o   = state;

    // logika next-state
    always_comb begin
        next = state;
        case (state)
            IDLE:     if (tgt != 0) begin
                          if (dir_req != dir)   next = DEADTIME;
                          else                  next = RAMP;
                      end
            RAMP:     if (stop_req)             next = BRAKE;
                      else if (duty == tgt)     next = RUN;
            RUN:      if (stop_req)             next = BRAKE;
                      else if (duty != tgt)     next = RAMP;
                      else if (duty == 0)       next = IDLE;
            BRAKE:    if (!stop_req)            next = RAMP;
                      else if (duty == 0) begin
                          if (dir_req != dir)   next = DEADTIME;
                          else                  next = IDLE;
                      end
            DEADTIME: if (dead_done)            next = IDLE;
            default:                            next = IDLE;
        endcase
    end

    // register state dan datapath
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            timer <= '0;
            duty  <= '0;
            dir   <= 1'b0;
        end else begin
            state <= next;

            if (next != state)                        timer <= '0;
            else if (state == DEADTIME)               timer <= timer + 1'b1;
            else if (state == RAMP || state == BRAKE) timer <= step ? '0 : timer + 1'b1;

            if (next == state && step) begin
                if (state == RAMP && duty < tgt)       duty <= duty + 1'b1;
                else if (state == RAMP && duty > tgt)  duty <= duty - 1'b1;
                else if (state == BRAKE && duty != 0)  duty <= duty - 1'b1;
            end

            if (state == DEADTIME && dead_done) dir <= dir_req;
        end
    end
endmodule
