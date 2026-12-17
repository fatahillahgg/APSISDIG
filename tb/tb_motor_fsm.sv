`timescale 1ns/1ps
module tb_motor_fsm;
    logic       clk = 0, rst_n = 0, run = 0, dir_req = 0;
    logic [6:0] target = 0;
    logic [6:0] duty;
    logic       dir;
    logic [2:0] state_o;
    int         errors = 0;
    bit [4:0]   seen = 0;

    // waktu diperkecil supaya simulasi cepat
    motor_fsm #(.RAMP_TICKS(4), .DEAD_TICKS(10)) dut (.*);

    always #10 clk = ~clk;

    logic [6:0] duty_q = 0;
    logic       dir_q = 0;

    // pemeriksaan keamanan di setiap clock
    always @(negedge clk) if (rst_n) begin
        seen[state_o] = 1;
        if (duty > 100) begin $display("FAIL  duty > 100"); errors++; end
        if (int'(duty) - int'(duty_q) > 1 || int'(duty_q) - int'(duty) > 1) begin
            $display("FAIL  duty melompat"); errors++;
        end
        if (dir != dir_q && (duty != 0 || duty_q != 0)) begin
            $display("FAIL  arah dibalik saat motor berputar"); errors++;
        end
        duty_q = duty;
        dir_q  = dir;
    end

    task automatic expect_at(input int d, input bit dr, input int st, input string name);
        repeat (1000) @(negedge clk);
        if (duty == d && dir == dr && state_o == st)
            $display("PASS  %-24s duty=%0d dir=%0d", name, duty, dir);
        else begin
            $display("FAIL  %-24s duty=%0d dir=%0d state=%0d", name, duty, dir, state_o);
            errors++;
        end
    endtask

    initial begin
        $dumpfile("motor.vcd");
        $dumpvars(0, tb_motor_fsm);
        repeat (3) @(negedge clk);
        rst_n = 1;
        expect_at(0, 0, 0, "diam setelah reset");
        run = 1; target = 60;     expect_at(60,  0, 2, "soft-start ke 60%");
        target = 90;              expect_at(90,  0, 2, "naik ke 90%");
        target = 30;              expect_at(30,  0, 2, "turun ke 30%");
        target = 127;             expect_at(100, 0, 2, "batas 100%");
        dir_req = 1;              expect_at(100, 1, 2, "ganti arah");
        run = 0;                  expect_at(0,   1, 0, "stop");
        dir_req = 0; run = 1;     expect_at(100, 0, 2, "start arah lain");
        run = 0; repeat (20) @(negedge clk);
        run = 1;                  expect_at(100, 0, 2, "batal stop saat rem");
        target = 0;               expect_at(0,   0, 0, "target 0");
        if (seen != 5'b11111) begin $display("FAIL  ada state yang belum diuji"); errors++; end
        else $display("PASS  kelima state sudah dilewati");
        if (errors == 0) $display("== SEMUA TES PASS ==");
        else             $display("== %0d TES FAIL ==", errors);
        $finish;
    end
endmodule
