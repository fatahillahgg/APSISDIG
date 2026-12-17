load_package flow
project_new motor -overwrite
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEMA5F31C6
set_global_assignment -name TOP_LEVEL_ENTITY top_de1soc
foreach f {../src/pwm_core.sv ../src/motor_fsm.sv ../src/motor_core.sv top_de1soc.sv} {
    set_global_assignment -name SYSTEMVERILOG_FILE $f
}
set_global_assignment -name SDC_FILE motor.sdc
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
execute_flow -compile
project_close
