onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group Control -color White -label rst /led_output_fsm_tb/rst_tb
add wave -noupdate -expand -group Control -color White -label clk /led_output_fsm_tb/clk_tb
add wave -noupdate -expand -group Control -label current_state /led_output_fsm_tb/LED_FSM/current_state
add wave -noupdate -expand -group Control -color {Cornflower Blue} -label tim_enable /led_output_fsm_tb/LED_FSM/one_sec_tim_enable
add wave -noupdate -expand -group Control -color {Cornflower Blue} -label tim_done /led_output_fsm_tb/LED_FSM/one_sec_tim_done
add wave -noupdate -expand -group {Input Signals} -label push_button /led_output_fsm_tb/push_button_tb
add wave -noupdate -expand -group {Input Signals} -color Yellow -label switches -radix binary /led_output_fsm_tb/switches_tb
add wave -noupdate -expand -group {Input Signals} -label hps_led_ctrl /led_output_fsm_tb/hps_led_control_tb
add wave -noupdate -expand -group {LED Patterns} -label base_period_sig_tb /led_output_fsm_tb/base_period_sig_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label led_reg /led_output_fsm_tb/led_reg_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label pattern_0 /led_output_fsm_tb/pattern_0_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label pattern_1 /led_output_fsm_tb/pattern_1_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label pattern_2 /led_output_fsm_tb/pattern_2_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label pattern_3 /led_output_fsm_tb/pattern_3_tb
add wave -noupdate -expand -group {LED Patterns} -color Cyan -label pattern_4 /led_output_fsm_tb/pattern_4_tb
add wave -noupdate -expand -group {Output LEDs} -color Gold -label led -radix binary /led_output_fsm_tb/led_tb
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1130 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 166
configure wave -valuecolwidth 48
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {5619 ns}
