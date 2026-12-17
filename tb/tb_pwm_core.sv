`timescale 1ns/1ps
module tb_pwm_core;
    localparam int PERIOD = 2500;

    logic       clk = 0, rst_n = 0, en = 1;
    logic [6:0] duty = 0;
    logic       pwm_out;
    int         errors = 0;

    pwm_core #(.PERIOD(PERIOD)) dut (.*);

    always #10 clk = ~clk;                 // 50 MHz

    // hitung jumlah clock HIGH dalam satu periode penuh
    task automatic measure(output int high);
        high = 0;
        repeat (PERIOD) begin
            high += pwm_out;
            @(negedge clk);
        end
    endtask

    task automatic check(input int got, input int exp, input string name);
        if (got == exp) $display("PASS  %-22s high=%0d", name, got);
        else begin
            $display("FAIL  %-22s high=%0d expected=%0d", name, got, exp);
            errors++;
        end
    endtask

    // duty diubah di awal periode: periode itu masih pakai nilai lama
    task automatic run(input int d, input int old_d, input string name);
        int high;
        duty = d;
        measure(high);
        check(high, ((old_d > 100) ? 100 : old_d) * PERIOD / 100, {name, " (lama)"});
        measure(high);
        check(high, ((d > 100) ? 100 : d) * PERIOD / 100, {name, " (baru)"});
    endtask

    initial begin
        int high;
        $dumpfile("pwm.vcd");
        $dumpvars(0, tb_pwm_core);
        repeat (3) @(posedge clk);
        @(negedge clk) rst_n = 1;          // cnt = 0, awal periode
        // mulai ukur tepat di cnt = 0
        run(25,  0,   "duty 25");
        run(50,  25,  "duty 50");
        run(75,  50,  "duty 75");
        run(100, 75,  "duty 100");
        run(127, 100, "duty 127 (dibatasi)");
        run(0,   100, "duty 0");
        run(50,  0,   "duty 50 lagi");
        en = 0;
        #1;                                // tunggu pwm_out ter-update
        measure(high);
        check(high, 0, "enable = 0");
        if (errors == 0) $display("== SEMUA TES PASS ==");
        else             $display("== %0d TES FAIL ==", errors);
        $finish;
    end
endmodule
