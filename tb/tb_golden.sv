`timescale 1ns/1ps
module tb_golden;
    logic       clk = 0, rst_n = 0, run = 0, dir_req = 0;
    logic [6:0] speed = 0, duty;
    logic       pwm, dir;
    logic [2:0] state;

    motor_core #(.PERIOD(100), .RAMP_TICKS(4), .DEAD_TICKS(10)) dut (.*);

    always #10 clk = ~clk;

    int fd, n = 0, errors = 0, covered = 0;
    int v_rst, v_run, v_dir, v_spd, e_pwm, e_dir, e_duty, e_state;
    int hit [5][5];
    int prev = 0;

    // 11 transisi FSM, ditulis sebagai {asal, tujuan} dalam oktal
    function automatic int pasangan(input int i);
        case (i)
            0: return 'o01;  1: return 'o04;  2: return 'o13;  3: return 'o12;
            4: return 'o23;  5: return 'o21;  6: return 'o20;  7: return 'o31;
            8: return 'o34;  9: return 'o30;  default: return 'o40;
        endcase
    endfunction

    function automatic string nama(input int s);
        case (s)
            0: return "IDLE";   1: return "RAMP";   2: return "RUN";
            3: return "BRAKE";  default: return "DEADTIME";
        endcase
    endfunction

    initial begin
        $dumpfile("golden.vcd");
        $dumpvars(0, tb_golden);
        fd = $fopen("vectors.txt", "r");
        if (fd == 0) begin $display("FAIL  vectors.txt tidak ada"); $finish; end
        while ($fscanf(fd, "%d %d %d %d %d %d %d %d",
                       v_rst, v_run, v_dir, v_spd, e_pwm, e_dir, e_duty, e_state) == 8) begin
            @(negedge clk);
            rst_n = v_rst; run = v_run; dir_req = v_dir; speed = v_spd;
            @(posedge clk);
            #1;
            n++;
            if (pwm !== e_pwm || dir !== e_dir || duty !== e_duty || state !== e_state) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL  clock %0d: pwm=%0d/%0d dir=%0d/%0d duty=%0d/%0d state=%0d/%0d",
                             n, pwm, e_pwm, dir, e_dir, duty, e_duty, state, e_state);
            end
            if (rst_n) hit[prev][state]++;
            prev = state;
        end
        for (int i = 0; i < 11; i++) begin
            int dari, ke;
            dari = pasangan(i) / 8;
            ke   = pasangan(i) % 8;
            $display("%-8s -> %-8s : %0d kali", nama(dari), nama(ke), hit[dari][ke]);
            if (hit[dari][ke] > 0) covered++;
        end
        $display("Clock dibandingkan : %0d", n);
        $display("Transisi teruji    : %0d / 11", covered);
        if (errors == 0 && covered == 11 && n > 0) $display("== SEMUA TES PASS ==");
        else $display("== FAIL: %0d beda, %0d transisi ==", errors, covered);
        $finish;
    end
endmodule
