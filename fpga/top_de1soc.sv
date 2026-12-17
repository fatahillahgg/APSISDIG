// Angka 0..9 ke 7-segment DE1-SoC (aktif rendah)
module seg7 (input logic [3:0] d, output logic [6:0] hex);
    always_comb
        case (d)
            4'd0: hex = 7'b1000000;
            4'd1: hex = 7'b1111001;
            4'd2: hex = 7'b0100100;
            4'd3: hex = 7'b0110000;
            4'd4: hex = 7'b0011001;
            4'd5: hex = 7'b0010010;
            4'd6: hex = 7'b0000010;
            4'd7: hex = 7'b1111000;
            4'd8: hex = 7'b0000000;
            4'd9: hex = 7'b0010000;
            default: hex = 7'b1111111;
        endcase
endmodule

// SW[6:0] kecepatan, SW[8] arah, KEY[1] start/stop, KEY[0] reset
module top_de1soc #(
    parameter int PERIOD     = 2500,
    parameter int RAMP_TICKS = 500_000,
    parameter int DEAD_TICKS = 50_000
) (
    input  logic       CLOCK_50,
    input  logic [9:0] SW,
    input  logic [3:0] KEY,
    output logic [9:0] LEDR,
    output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output logic [1:0] GPIO_0              // [0]=PWM, [1]=DIR ke driver H-bridge
);
    // sinkronisasi input dari switch dan tombol
    logic [9:0] sw1, sw;
    logic       rst1, rst_n;
    logic       key1, key2, key3, run;
    always_ff @(posedge CLOCK_50) begin
        sw1  <= SW;       sw    <= sw1;
        rst1 <= KEY[0];   rst_n <= rst1;
        key1 <= KEY[1];   key2  <= key1;   key3 <= key2;
        // tombol aktif rendah: sekali tekan membalik status start/stop
        if (!rst_n)            run <= 1'b0;
        else if (key3 & ~key2) run <= ~run;
    end

    logic [6:0] duty;
    logic       dir, pwm;
    logic [2:0] state;

    motor_core #(.PERIOD(PERIOD), .RAMP_TICKS(RAMP_TICKS), .DEAD_TICKS(DEAD_TICKS)) u_core (
        .clk(CLOCK_50), .rst_n(rst_n), .run(run), .dir_req(sw[8]),
        .speed(sw[6:0]), .pwm(pwm), .dir(dir), .duty(duty), .state(state));

    assign GPIO_0 = {dir, pwm};
    assign LEDR   = {run, 4'b0, state, dir, pwm};

    // pecah duty menjadi ratusan, puluhan, satuan tanpa pembagi
    logic [3:0] ratus, puluh, satu;
    logic [6:0] sisa;
    always_comb begin
        ratus = (duty >= 7'd100) ? 4'd1 : 4'd0;
        sisa  = (duty >= 7'd100) ? duty - 7'd100 : duty;
        puluh = 4'd0;
        for (int i = 1; i <= 9; i++)
            if (sisa >= 7'(i * 10)) puluh = 4'(i);
        satu  = 4'(sisa - 7'(puluh) * 7'd10);
    end

    seg7 h0 (.d(satu),          .hex(HEX0));
    seg7 h1 (.d(puluh),         .hex(HEX1));
    seg7 h2 (.d(ratus),         .hex(HEX2));
    seg7 h3 (.d({1'b0, state}), .hex(HEX3));
    seg7 h5 (.d({3'b0, dir}),   .hex(HEX5));
    assign HEX4 = 7'b1111111;
endmodule
