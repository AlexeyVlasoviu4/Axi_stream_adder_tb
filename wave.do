onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /farrow_filter_tb/aclk
add wave -noupdate /farrow_filter_tb/aresetn
add wave -noupdate -expand -group inf_in_1 /farrow_filter_tb/m_vif_farrow_filter/tvalid
add wave -noupdate -expand -group inf_in_1 /farrow_filter_tb/m_vif_farrow_filter/tready
add wave -noupdate -expand -group inf_in_1 /farrow_filter_tb/m_vif_farrow_filter/tdata
add wave -noupdate -expand -group inf_out /farrow_filter_tb/s_vif_farrow_filter/tvalid
add wave -noupdate -expand -group inf_out /farrow_filter_tb/s_vif_farrow_filter/tready
add wave -noupdate -expand -group inf_out /farrow_filter_tb/s_vif_farrow_filter/tdata
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits us
update
WaveRestoreZoom {0 ps} {1904 ps}
