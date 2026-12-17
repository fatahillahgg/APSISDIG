`timescale 1ns/1ps
module tb_top;
    logic       CLOCK_50 = 0;
    logic [9:0] SW = 0;
    logic [3:0] KEY = 4'b1110;
    bit         jalan = 0;
    logic [9:0] LEDR;
    logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [1:0] GPIO_0;
    int         errors = 0;

    top_de1soc #(.PERIOD(100), .RAMP_TICKS(4), .DEAD_TICKS(200)) dut (.*);

    always #10 CLOCK_50 = ~CLOCK_50;

    function automatic int angka(input logic [6:0] h);
        case (h)
            7'b1000000: return 0;  7'b1111001: return 1;
            7'b0100100: return 2;  7'b0110000: return 3;
            7'b0011001: return 4;  7'b0010010: return 5;
            7'b0000010: return 6;  7'b1111000: return 7;
            7'b0000000: return 8;  7'b0010000: return 9;
            default:    return -1000;
        endcase
    endfunction

    task automatic cek(input int spd, input bit d, input bit on);
        int tampil, a;
        SW = {1'b0, d, 1'b0, 7'(spd)};
        if (on != jalan) begin             // tekan tombol start/stop
            KEY[1] = 0; repeat (5) @(negedge CLOCK_50);
            KEY[1] = 1; jalan = on;
        end
        repeat (2000) @(negedge CLOCK_50);
        a = 0;
        repeat (100) begin
            a += GPIO_0[0];
            @(negedge CLOCK_50);
        end
        tampil = angka(HEX2) * 100 + angka(HEX1) * 10 + angka(HEX0);
        if (tampil == (on ? spd : 0) && a == (on ? spd : 0)
                                     && GPIO_0[1] == d)
            $display("PASS  run=%0d dir=%0d HEX=%0d PWM=%0d%% DIR=%0d", on, d, tampil, a, GPIO_0[1]);
        else begin
            $display("FAIL  run=%0d dir=%0d HEX=%0d PWM=%0d%% DIR=%0d", on, d, tampil, a, GPIO_0[1]);
            errors++;
        end
    endtask

    initial begin
        repeat (5) @(negedge CLOCK_50);
        KEY = 4'b1111;
        repeat (5) @(negedge CLOCK_50);
        cek(7,   0, 1);
        cek(60,  0, 1);
        cek(99,  0, 1);
        cek(100, 0, 1);
        cek(45,  1, 1);
        cek(45,  1, 0);
        if (errors == 0) $display("== SEMUA TES PASS ==");
        else             $display("== %0d TES FAIL ==", errors);
        $finish;
    end
endmodule
