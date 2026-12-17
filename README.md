# APSISDIG: Pengendali Motor DC Berbasis PWM

Tugas besar ACK3DAB3 Aplikasi Sistem Digital. Core SystemVerilog dengan FSM
(IDLE, RAMP, RUN, BRAKE, DEADTIME) untuk soft-start, pengereman bertahap, dan
dead-time, diimplementasikan untuk FPGA (DE1-SoC) dan ASIC (sky130A).

## Struktur

| Folder | Isi |
|---|---|
| `src/` | `pwm_core`, `motor_fsm`, `motor_core` |
| `tb/` | Testbench, golden model Python, dan log hasil |
| `fpga/` | Wrapper `top_de1soc`, skrip Quartus, dan laporan |
| `librelane/` | Konfigurasi LibreLane; `results/` berisi GDS, gambar layout, dan metrik |

## Simulasi (Icarus Verilog)

```bash
cd tb
python3 golden.py
iverilog -g2012 -o tb_pwm_core.vvp tb_pwm_core.sv ../src/pwm_core.sv && vvp tb_pwm_core.vvp
iverilog -g2012 -o tb_motor_fsm.vvp tb_motor_fsm.sv ../src/motor_fsm.sv && vvp tb_motor_fsm.vvp
iverilog -g2012 -o tb_golden.vvp tb_golden.sv ../src/*.sv && vvp tb_golden.vvp
iverilog -g2012 -o tb_top.vvp tb_top.sv ../src/*.sv ../fpga/top_de1soc.sv && vvp tb_top.vvp
```

## FPGA (Quartus Prime Lite)

```bash
cd fpga && quartus_sh -t build.tcl
```

Pin belum di-assign dan desain belum didemonstrasikan di papan.

## ASIC (LibreLane)

```bash
cd librelane && librelane config.json
```
