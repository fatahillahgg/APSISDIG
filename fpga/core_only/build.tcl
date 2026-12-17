load_package flow
project_new core -overwrite
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEMA5F31C6
set_global_assignment -name TOP_LEVEL_ENTITY motor_core
foreach f {pwm_core.sv motor_fsm.sv motor_core.sv} {
    set_global_assignment -name SYSTEMVERILOG_FILE ../../src/$f
}
set_global_assignment -name SDC_FILE core.sdc
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
execute_flow -compile
project_close
